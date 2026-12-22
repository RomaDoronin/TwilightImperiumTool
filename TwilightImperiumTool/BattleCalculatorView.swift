import SwiftUI

struct BattleCalculatorView: View {
    @State private var mode = BattleMode.space
    @State private var attacker: [BattleUnit: Int] = [:]
    @State private var defender: [BattleUnit: Int] = [:]
    @State private var outcomes: BattleCalculator.Outcomes?
    @State private var isCalculating = false

    var body: some View {
        GameScreen(title: "Калькулятор боя") {
            Group {
                Picker("Тип боя", selection: $mode) {
                    ForEach(BattleMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                fleet("Атакующий", counts: $attacker)
                fleet("Защитник", counts: $defender)
            }
            .disabled(isCalculating)

            Text("Базовые юниты TI4. Без флагманов, улучшений, фракционных эффектов, карт и отступления. Сначала поглощается урон, затем потери назначаются юнитам с наименьшим средним числом попаданий.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            GameActionButton(isCalculating ? "Расчёт…" : "Рассчитать", action: calculate)
                .disabled(isCalculating || !hasUnits(attacker) || !hasUnits(defender))
        }
        .navigationDestination(item: $outcomes) { outcomes in
            BattleProbabilitiesView(outcomes: outcomes)
        }
    }

    private func calculate() {
        let mode = mode
        let attacker = attacker
        let defender = defender
        isCalculating = true

        Task {
            outcomes = await Task.detached(priority: .userInitiated) {
                var random = SystemRandomNumberGenerator()
                return BattleCalculator.estimateOutcomes(
                    mode: mode,
                    attacker: attacker,
                    defender: defender,
                    using: &random
                )
            }.value
            isCalculating = false
        }
    }

    private func fleet(_ title: String, counts: Binding<[BattleUnit: Int]>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline)
            ForEach(mode.units, id: \.self) { unit in
                let count = Binding(
                    get: { counts.wrappedValue[unit, default: 0] },
                    set: { counts.wrappedValue[unit] = $0 }
                )
                Stepper(value: count, in: 0...99) {
                    Text("\(unit.rawValue) — \(count.wrappedValue)")
                        .monospacedDigit()
                }
            }
        }
        .padding(16)
        .background(GameStyle.surface, in: RoundedRectangle(cornerRadius: 14))
    }

    private func hasUnits(_ counts: [BattleUnit: Int]) -> Bool {
        mode.units.contains { counts[$0, default: 0] > 0 }
    }
}


private struct BattleProbabilitiesView: View {
    let outcomes: BattleCalculator.Outcomes

    var body: some View {
        let percentages = outcomes.percentages

        GameScreen(title: "Вероятности") {
            probability("Атакующий", percent: percentages.attacker)
            probability("Защитник", percent: percentages.defender)
            probability("Ничья", percent: percentages.draw)
        }
    }

    private func probability(_ label: String, percent: Int) -> some View {
        LabeledContent(label) {
            Text(Double(percent) / 100, format: .percent.precision(.fractionLength(0)))
                .monospacedDigit()
        }
    }
}
