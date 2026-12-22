import Foundation

struct HomePresenter {
    let router: GameRouter

    func battleCalculatorTapped() {
        router.presentBattleCalculator()
    }

    func planetsTapped() {
        router.presentPlanets()
    }

    func startGameTapped() {
        router.presentNewGame()
    }
}

struct NewGamePresenter {
    struct State {
        fileprivate(set) var playerCount = 4
        let playerCounts = GameSetup.playerCounts
    }

    let router: GameRouter

    func playerCountChanged(_ playerCount: Int, state: inout State) {
        guard state.playerCounts.contains(playerCount) else { return }
        state.playerCount = playerCount
    }

    func nextTapped(state: State) {
        router.presentPlayerNames(playerCount: state.playerCount)
    }
}

struct PlayerNamesPresenter {
    let playerCount: Int
    let router: GameRouter

    func normalizedNames(_ names: [String]) -> [String] {
        names.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    func canContinue(_ names: [String]) -> Bool {
        names.count == playerCount && normalizedNames(names).allSatisfy { !$0.isEmpty }
    }

    func nextTapped(names: [String]) {
        guard canContinue(names) else { return }
        router.presentFirstPlayer(playerNames: normalizedNames(names))
    }
}

struct FirstPlayerPresenter {
    struct State {
        let playerNames: [String]
        fileprivate(set) var chosenNumbers: [Int] = []
        fileprivate(set) var winningNumber: Int?

        var numbers: ClosedRange<Int> { 1...playerNames.count }

        var currentPlayerName: String? {
            guard playerNames.indices.contains(chosenNumbers.count) else { return nil }
            return playerNames[chosenNumbers.count]
        }

        var firstPlayer: Int? {
            guard let winningNumber else { return nil }
            return chosenNumbers.firstIndex(of: winningNumber).map { $0 + 1 }
        }

        func playerName(for number: Int) -> String? {
            chosenNumbers.firstIndex(of: number).map { playerNames[$0] }
        }
    }

    let playerNames: [String]
    let router: GameRouter

    func makeState() -> State {
        State(playerNames: playerNames)
    }

    func numberTapped(_ number: Int, state: inout State) {
        guard state.currentPlayerName != nil,
              state.numbers.contains(number),
              !state.chosenNumbers.contains(number) else { return }
        state.chosenNumbers.append(number)
    }

    func determineTapped(state: inout State) {
        guard state.currentPlayerName == nil, state.winningNumber == nil else { return }
        state.winningNumber = state.numbers.randomElement()
    }

    func chooseFactionsTapped(state: State) {
        guard let firstPlayer = state.firstPlayer else { return }
        router.presentFactionSelection(setup: GameSetup(playerNames: state.playerNames, firstPlayer: firstPlayer))
    }
}

struct FactionSelectionPresenter {
    struct State {
        let playerCount: Int
        fileprivate let factionOrder: [Faction]
        fileprivate let playerOrder: [Int]
        fileprivate(set) var reservedNumbers: [Int] = []

        var factionNumbers: ClosedRange<Int> { 1...factionOrder.count }
        var requiredCount: Int { playerCount * 2 }
        var isComplete: Bool { reservedNumbers.count == requiredCount }
        var currentPlayer: Int { playerOrder[reservedNumbers.count / 2] }
        var currentPlayerPickCount: Int { reservedNumbers.count % 2 }

        func playerNumber(for number: Int) -> Int? {
            reservedNumbers.firstIndex(of: number).map { playerOrder[$0 / 2] }
        }
    }

    let setup: GameSetup
    let router: GameRouter

    func makeState() -> State {
        State(
            playerCount: setup.playerCount,
            factionOrder: Faction.catalog.shuffled(),
            playerOrder: setup.factionDraftOrder
        )
    }

    func factionNumberTapped(_ number: Int, state: inout State) {
        guard !state.isComplete,
              state.factionNumbers.contains(number),
              !state.reservedNumbers.contains(number) else { return }
        state.reservedNumbers.append(number)
    }

    func draftTapped(state: State) {
        guard state.isComplete else { return }
        let options = state.reservedNumbers.map { number in
            DraftOption(number: number, faction: state.factionOrder[number - 1])
        }
        router.presentDraft(setup: setup, options: options)
    }
}

struct FactionDraftPresenter {
    struct State {
        fileprivate let options: [[DraftOption]]
        fileprivate let playerOrder: [Int]
        fileprivate(set) var players: [PlayerFaction] = []
        fileprivate(set) var selectedFaction: Faction?

        var currentPlayer: Int { playerOrder[min(players.count, playerOrder.count - 1)] }
        var playerCount: Int { options.count }

        var currentOptions: [DraftOption] {
            guard options.indices.contains(players.count) else { return [] }
            return options[players.count]
        }
    }

    let setup: GameSetup
    let options: [DraftOption]
    let router: GameRouter

    func makeState() -> State {
        let pairs = stride(from: 0, to: options.count, by: 2).map { index in
            [options[index], options[index + 1]]
        }
        return State(options: pairs, playerOrder: setup.factionDraftOrder)
    }

    func factionTapped(_ option: DraftOption, state: inout State) {
        guard state.currentOptions.contains(option) else { return }
        state.selectedFaction = option.faction
    }

    func confirmTapped(state: inout State) {
        guard let faction = state.selectedFaction else { return }
        state.players.append(PlayerFaction(playerNumber: state.currentPlayer, faction: faction))
        state.selectedFaction = nil

        if state.players.count == state.playerCount {
            router.presentSuccess(result: GameResult(setup: setup, players: state.players))
        }
    }
}

struct SuccessPresenter {
    let result: GameResult

    var players: [PlayerFaction] {
        result.setup.factionDraftOrder.compactMap { number in
            result.players.first { $0.playerNumber == number }
        }
    }
}
