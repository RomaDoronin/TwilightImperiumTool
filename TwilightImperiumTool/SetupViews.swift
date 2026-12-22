import SwiftUI

struct HomeView: View {
    let presenter: HomePresenter

    var body: some View {
        GameScreen(title: "Twilight Imperium Tools") {
            Image(systemName: "sparkles")
                .font(.system(size: 56, weight: .light))
                .foregroundStyle(GameStyle.accent)
                .frame(maxWidth: .infinity, minHeight: 160)
                .accessibilityHidden(true)

            GameActionButton("Начать игру", action: presenter.startGameTapped)
            GameActionButton("Планеты", action: presenter.planetsTapped)
            GameActionButton("Калькулятор боя", action: presenter.battleCalculatorTapped)
        }
    }
}

struct NewGameView: View {
    let presenter: NewGamePresenter
    @State private var state = NewGamePresenter.State()

    var body: some View {
        GameScreen(title: "Новая игра") {
            Stepper(
                value: Binding(
                    get: { state.playerCount },
                    set: { presenter.playerCountChanged($0, state: &state) }
                ),
                in: state.playerCounts
            ) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Сколько человек играет")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(state.playerCount, format: .number)
                        .font(.title2.bold().monospacedDigit())
                }
            }
            .padding(16)
            .background(GameStyle.surface, in: RoundedRectangle(cornerRadius: 14))

            GameActionButton("Далее") {
                presenter.nextTapped(state: state)
            }
        }
    }
}

struct PlayerNamesView: View {
    let presenter: PlayerNamesPresenter
    @State private var names: [String]

    init(presenter: PlayerNamesPresenter) {
        self.presenter = presenter
        _names = State(initialValue: Array(repeating: "", count: presenter.playerCount))
    }

    var body: some View {
        GameScreen(title: "Имена игроков") {
            Text("Введите имена игроков в порядке по часовой стрелке")
                .foregroundStyle(.secondary)

            VStack(spacing: 10) {
                ForEach(names.indices, id: \.self) { index in
                    TextField("Игрок \(index + 1)", text: $names[index], prompt: Text("Игрок \(index + 1) · Имя и фамилия"))
                        .textContentType(.name)
                        .textInputAutocapitalization(.words)
                        .padding(16)
                        .background(GameStyle.surface, in: RoundedRectangle(cornerRadius: 12))
                }
            }

            GameActionButton("Далее") {
                presenter.nextTapped(names: names)
            }
            .disabled(!presenter.canContinue(names))
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

struct FirstPlayerView: View {
    let presenter: FirstPlayerPresenter
    @State private var state: FirstPlayerPresenter.State

    init(presenter: FirstPlayerPresenter) {
        self.presenter = presenter
        _state = State(initialValue: presenter.makeState())
    }

    var body: some View {
        GameScreen(title: "Определение председателя") {
            if let firstPlayer = state.firstPlayer, let winningNumber = state.winningNumber {
                VStack(spacing: 8) {
                    Text("Выпало число \(winningNumber)")
                        .foregroundStyle(.secondary)
                    Text(state.playerNames[firstPlayer - 1])
                        .font(.largeTitle.bold())
                        .foregroundStyle(GameStyle.accent)
                    Text("Председатель")
                        .font(.headline)
                }
                .multilineTextAlignment(.center)
                .accessibilityElement(children: .combine)
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(GameStyle.surface, in: RoundedRectangle(cornerRadius: 14))

                GameActionButton("Выбрать фракции") {
                    presenter.chooseFactionsTapped(state: state)
                }
            } else {
                if let playerName = state.currentPlayerName {
                    Text(playerName)
                        .font(.title2.bold())
                    Text("Выберите свободное число от 1 до \(state.numbers.upperBound)")
                        .foregroundStyle(.secondary)
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 68), spacing: 10)], spacing: 10) {
                    ForEach(state.numbers, id: \.self) { number in
                        numberButton(number)
                    }
                }

                if state.currentPlayerName == nil {
                    GameActionButton("Определить председателя") {
                        presenter.determineTapped(state: &state)
                    }
                }
            }
        }
    }

    private func numberButton(_ number: Int) -> some View {
        let playerName = state.playerName(for: number)
        return Button {
            presenter.numberTapped(number, state: &state)
        } label: {
            VStack(spacing: 4) {
                Text(number, format: .number)
                    .font(.title3.bold().monospacedDigit())
                if let playerName {
                    Text(playerName)
                        .font(.caption)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 4)
            .foregroundStyle(playerName == nil ? Color.primary : GameStyle.accent)
            .background(GameStyle.surface, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .disabled(playerName != nil)
    }
}
