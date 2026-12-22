import Observation

enum GameRoute: Hashable {
    case battleCalculator
    case planets
    case newGame
    case playerNames(playerCount: Int)
    case firstPlayer(playerNames: [String])
    case factionSelection(GameSetup)
    case draft(GameSetup, options: [DraftOption])
    case success(GameResult)
}

@Observable
final class GameRouter {
    var path: [GameRoute] = []

    func presentBattleCalculator() {
        push(.battleCalculator)
    }

    func presentPlanets() {
        push(.planets)
    }

    func presentNewGame() {
        push(.newGame)
    }

    func presentPlayerNames(playerCount: Int) {
        push(.playerNames(playerCount: playerCount))
    }

    func presentFirstPlayer(playerNames: [String]) {
        push(.firstPlayer(playerNames: playerNames))
    }

    func presentFactionSelection(setup: GameSetup) {
        push(.factionSelection(setup))
    }

    func presentDraft(setup: GameSetup, options: [DraftOption]) {
        push(.draft(setup, options: options))
    }

    func presentSuccess(result: GameResult) {
        path = [.success(result)]
    }

    private func push(_ route: GameRoute) {
        guard path.last != route else { return }
        path.append(route)
    }
}
