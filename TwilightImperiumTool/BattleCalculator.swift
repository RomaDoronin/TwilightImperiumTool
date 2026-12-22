import Foundation

nonisolated enum BattleMode: String, CaseIterable {
    case space = "Космический"
    case ground = "Наземный"

    var units: [BattleUnit] {
        switch self {
        case .space: [.fighter, .destroyer, .carrier, .cruiser, .dreadnought, .warSun]
        case .ground: [.infantry, .mech]
        }
    }
}

nonisolated enum BattleUnit: String {
    case fighter = "Истребитель I"
    case destroyer = "Эсминец I"
    case carrier = "Авианосец I"
    case cruiser = "Крейсер I"
    case dreadnought = "Дредноут I"
    case warSun = "Звезда смерти"
    case infantry = "Пехота I"
    case mech = "Мех"

    var combat: Int {
        switch self {
        case .fighter, .destroyer, .carrier: 9
        case .cruiser: 7
        case .dreadnought: 5
        case .warSun: 3
        case .infantry: 8
        case .mech: 6
        }
    }

    var expectedHits: Double { Double(dice * (11 - combat)) / 10 }

    var dice: Int { self == .warSun ? 3 : 1 }

    var sustainsDamage: Bool {
        self == .dreadnought || self == .warSun || self == .mech
    }
}

nonisolated struct BattleResult: Sendable {
    let outcome: String
    let rounds: [String]
}

nonisolated enum BattleCalculator {
    private static let epsilon = 0.000001

    private struct Stack {
        let unit: BattleUnit
        var ready: Double
        var damaged = 0.0

        var count: Double { ready + damaged }
        var expectedHits: Double { count * unit.expectedHits }

        mutating func remove(_ hits: Double) -> Double {
            let removed = min(count, hits)
            let damagedRemoved = min(damaged, removed)
            damaged -= damagedRemoved
            ready -= removed - damagedRemoved
            return hits - removed
        }
    }

    static func calculate(
        mode: BattleMode,
        attacker: [BattleUnit: Int],
        defender: [BattleUnit: Int]
    ) -> BattleResult {
        let units = casualtyOrder(for: mode)
        var attack = fleet(units, counts: attacker)
        var defense = fleet(units, counts: defender)
        var rounds: [String] = []

        if let fighter = units.firstIndex(of: .fighter) {
            let attackBarrage = Double(attacker[.destroyer, default: 0]) * 2 * 0.2
            let defenseBarrage = Double(defender[.destroyer, default: 0]) * 2 * 0.2
            if attackBarrage + defenseBarrage > 0 {
                _ = attack[fighter].remove(defenseBarrage)
                _ = defense[fighter].remove(attackBarrage)
                rounds.append("Заградительный огонь · " + detail(attackBarrage, defenseBarrage, attack, defense))
            }
        }

        var round = 0
        while total(attack) > epsilon && total(defense) > epsilon {
            round += 1
            let attackHits = attack.reduce(0) { $0 + $1.expectedHits }
            let defenseHits = defense.reduce(0) { $0 + $1.expectedHits }
            apply(defenseHits, to: &attack)
            apply(attackHits, to: &defense)
            rounds.append("Раунд \(round) · " + detail(attackHits, defenseHits, attack, defense))
        }

        let outcome: String
        if total(attack) > epsilon {
            outcome = "Победа атакующего"
        } else if total(defense) > epsilon {
            outcome = "Победа защитника"
        } else {
            outcome = "Взаимное уничтожение"
        }
        return BattleResult(outcome: outcome, rounds: rounds)
    }

    static let trials = 10_000

    struct Outcomes: Hashable, Sendable {
        var attackerWins = 0
        var defenderWins = 0
        var draws = 0

        var percentages: (attacker: Int, defender: Int, draw: Int) {
            let counts = [attackerWins, defenderWins, draws]
            let total = counts.reduce(0, +)
            guard total > 0 else { return (0, 0, 0) }

            let scaled = counts.map { $0 * 100 }
            var rounded = scaled.map { $0 / total }
            let priority = scaled.indices.sorted { left, right in
                let leftRemainder = scaled[left] % total
                let rightRemainder = scaled[right] % total
                if leftRemainder == rightRemainder { return left < right }
                return leftRemainder > rightRemainder
            }
            for index in priority.prefix(100 - rounded.reduce(0, +)) {
                rounded[index] += 1
            }
            return (rounded[0], rounded[1], rounded[2])
        }
    }

    static func estimateOutcomes<R: RandomNumberGenerator>(
        mode: BattleMode,
        attacker: [BattleUnit: Int],
        defender: [BattleUnit: Int],
        using random: inout R
    ) -> Outcomes {
        let units = casualtyOrder(for: mode)
        let initialAttack = fleet(units, counts: attacker)
        let initialDefense = fleet(units, counts: defender)
        let fighter = units.firstIndex(of: .fighter)
        var outcomes = Outcomes()

        for _ in 0..<trials {
            var attack = initialAttack
            var defense = initialDefense
            if let fighter {
                let attackHits = roll(attacker[.destroyer, default: 0] * 2, threshold: 9, using: &random)
                let defenseHits = roll(defender[.destroyer, default: 0] * 2, threshold: 9, using: &random)
                _ = attack[fighter].remove(Double(defenseHits))
                _ = defense[fighter].remove(Double(attackHits))
            }

            while total(attack) > 0 && total(defense) > 0 {
                let attackHits = rolledHits(attack, using: &random)
                let defenseHits = rolledHits(defense, using: &random)
                apply(Double(defenseHits), to: &attack)
                apply(Double(attackHits), to: &defense)
            }

            if total(attack) > 0 {
                outcomes.attackerWins += 1
            } else if total(defense) > 0 {
                outcomes.defenderWins += 1
            } else {
                outcomes.draws += 1
            }
        }

        return outcomes
    }

    private static func rolledHits<R: RandomNumberGenerator>(_ fleet: [Stack], using random: inout R) -> Int {
        fleet.reduce(0) { hits, stack in
            hits + roll(Int(stack.count) * stack.unit.dice, threshold: stack.unit.combat, using: &random)
        }
    }

    private static func roll<R: RandomNumberGenerator>(_ dice: Int, threshold: Int, using random: inout R) -> Int {
        var hits = 0
        for _ in 0..<dice {
            if Int.random(in: 1...10, using: &random) >= threshold {
                hits += 1
            }
        }
        return hits
    }

    private static func casualtyOrder(for mode: BattleMode) -> [BattleUnit] {
        // For equal firepower, preserve the unit later in the input list.
        return mode.units.enumerated().sorted { left, right in
            if left.element.expectedHits == right.element.expectedHits {
                return left.offset < right.offset
            }
            return left.element.expectedHits < right.element.expectedHits
        }.map(\.element)
    }

    private static func fleet(_ units: [BattleUnit], counts: [BattleUnit: Int]) -> [Stack] {
        units.map { Stack(unit: $0, ready: Double(counts[$0, default: 0])) }
    }

    private static func total(_ fleet: [Stack]) -> Double {
        fleet.reduce(0) { $0 + $1.count }
    }

    private static func detail(_ attackHits: Double, _ defenseHits: Double, _ attack: [Stack], _ defense: [Stack]) -> String {
        let format = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(2...6))
        return "средние попадания \(attackHits.formatted(format)) / \(defenseHits.formatted(format)) · остаток \(total(attack).formatted(format)) / \(total(defense).formatted(format))"
    }

    private static func apply(_ hits: Double, to fleet: inout [Stack]) {
        var remaining = hits
        for index in fleet.indices where fleet[index].unit.sustainsDamage && remaining > 0 {
            let absorbed = min(fleet[index].ready, remaining)
            fleet[index].ready -= absorbed
            fleet[index].damaged += absorbed
            remaining -= absorbed
        }
        for index in fleet.indices where remaining > 0 {
            remaining = fleet[index].remove(remaining)
        }
    }
}
