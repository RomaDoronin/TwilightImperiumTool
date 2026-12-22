import SwiftUI

struct FactionSelectionView: View {
    private static let playerColors: [Color] = [
        .cyan, .orange, .pink, .mint, .purple, .yellow, .blue, .red
    ]

    let presenter: FactionSelectionPresenter
    @State private var state: FactionSelectionPresenter.State

    init(presenter: FactionSelectionPresenter) {
        self.presenter = presenter
        _state = State(initialValue: presenter.makeState())
    }

    var body: some View {
        GameScreen(title: "Выбор фракций") {
            VStack(alignment: .leading, spacing: 8) {
                if !state.isComplete {
                    Text(presenter.setup.playerName(state.currentPlayer))
                        .font(.title2.bold())
                        .foregroundStyle(Self.playerColors[state.currentPlayer - 1])

                    if state.currentPlayerPickCount == 0 {
                        Text("Выберите два свободных номера")
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Выберите ещё один свободный номер")
                            .foregroundStyle(.secondary)
                    }
                }

                ProgressView(value: Double(state.reservedNumbers.count), total: Double(state.requiredCount)) {
                    Text("Забронировано \(state.reservedNumbers.count) из \(state.requiredCount)")
                        .font(.subheadline)
                }
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 52), spacing: 10)], spacing: 10) {
                ForEach(state.factionNumbers, id: \.self) { number in
                    numberButton(number)
                }
            }

            if state.isComplete {
                GameActionButton("Драфт") {
                    presenter.draftTapped(state: state)
                }
            }
        }
    }

    private func numberButton(_ number: Int) -> some View {
        let player = state.playerNumber(for: number)
        let playerColor = player.map { Self.playerColors[$0 - 1] }
        let shape = RoundedRectangle(cornerRadius: 12)

        return Button {
            presenter.factionNumberTapped(number, state: &state)
        } label: {
            Text(player.map { presenter.setup.playerInitials($0) } ?? number.formatted())
                .font(.title3.bold().monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: 58)
                .padding(.vertical, 4)
            .foregroundStyle(playerColor ?? Color.primary)
            .background {
                shape.fill(GameStyle.surface)
                if let playerColor {
                    shape.fill(playerColor.opacity(0.20))
                }
            }
            .overlay {
                shape.strokeBorder(playerColor ?? GameStyle.border, lineWidth: player == nil ? 1 : 2)
            }
        }
        .buttonStyle(.plain)
        .disabled(player != nil || state.isComplete)
        .accessibilityLabel(Text(player.map { presenter.setup.playerName($0) } ?? number.formatted()))
        .accessibilityAddTraits(player == nil ? [] : [.isSelected])
    }
}

struct FactionDraftView: View {
    let presenter: FactionDraftPresenter
    @State private var state: FactionDraftPresenter.State

    init(presenter: FactionDraftPresenter) {
        self.presenter = presenter
        _state = State(initialValue: presenter.makeState())
    }

    var body: some View {
        GameScreen(title: "Драфт фракций") {
            VStack(alignment: .leading, spacing: 8) {
                Text(presenter.setup.playerName(state.currentPlayer))
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                Text("Выберите одну из двух фракций")
                    .foregroundStyle(.secondary)
            }

            DraftCardRow(spacing: 12) {
                ForEach(state.currentOptions) { option in
                    factionCard(option)
                }
            }

            GameActionButton("Подтвердить") {
                presenter.confirmTapped(state: &state)
            }
            .disabled(state.selectedFaction == nil)
        }
    }

    private func factionCard(_ option: DraftOption) -> some View {
        let isSelected = state.selectedFaction == option.faction
        let shape = RoundedRectangle(cornerRadius: 16)

        return Button {
            presenter.factionTapped(option, state: &state)
        } label: {
            VStack(spacing: 16) {
                Color.clear
                    .aspectRatio(10.0 / 13.0, contentMode: .fit)
                    .fixedSize(horizontal: false, vertical: true)
                    .overlay {
                        Image(decorative: option.faction.imageName)
                            .resizable()
                            .scaledToFit()
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .accessibilityHidden(true)

                Text("№ \(option.number)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(GameStyle.accent)
                Text(option.faction.name)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxHeight: .infinity, alignment: .top)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? GameStyle.accent : Color.secondary)
                    .accessibilityHidden(true)
            }
            .multilineTextAlignment(.center)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 144, maxHeight: .infinity, alignment: .top)
            .padding(12)
            .foregroundStyle(Color.primary)
            .background(GameStyle.surface, in: shape)
            .overlay {
                shape.strokeBorder(isSelected ? GameStyle.accent : GameStyle.border, lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

private struct DraftCardRow: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }

        let totalSpacing = spacing * CGFloat(subviews.count - 1)
        let cardWidth: CGFloat
        if let width = proposal.width, width.isFinite {
            cardWidth = max(0, width - totalSpacing) / CGFloat(subviews.count)
        } else {
            cardWidth = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        }

        let cardProposal = ProposedViewSize(width: cardWidth, height: nil)
        let rowHeight = subviews.map { $0.sizeThatFits(cardProposal).height }.max() ?? 0
        return CGSize(width: cardWidth * CGFloat(subviews.count) + totalSpacing, height: rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }

        let totalSpacing = spacing * CGFloat(subviews.count - 1)
        let cardWidth = max(0, bounds.width - totalSpacing) / CGFloat(subviews.count)
        let cardProposal = ProposedViewSize(width: cardWidth, height: bounds.height)
        for (index, subview) in subviews.enumerated() {
            let x = bounds.minX + CGFloat(index) * (cardWidth + spacing)
            subview.place(at: CGPoint(x: x, y: bounds.minY), anchor: .topLeading, proposal: cardProposal)
        }
    }
}

struct SuccessView: View {
    let presenter: SuccessPresenter

    var body: some View {
        GameScreen(title: "Хорошей игры!") {
            VStack(alignment: .leading, spacing: 12) {
                Text("Фракции в игре")
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)

                ForEach(presenter.players) { player in
                    let isFirstPlayer = player.playerNumber == presenter.result.setup.firstPlayer
                    let cardShape = RoundedRectangle(cornerRadius: 14)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text(presenter.result.setup.playerName(player.playerNumber))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            if isFirstPlayer {
                                Text("Председатель")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.black)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(GameStyle.accent, in: Capsule())
                            }
                        }
                        Text(player.faction.name)
                            .font(.headline)
                    }
                    .accessibilityElement(children: .combine)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(GameStyle.surface, in: cardShape)
                    .overlay {
                        if isFirstPlayer {
                            cardShape.strokeBorder(GameStyle.accent, lineWidth: 2)
                        }
                    }
                }
            }
        }
    }
}
