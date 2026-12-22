struct GameSetup: Hashable {
    static let playerCounts = 3...(Faction.catalog.count / 2)

    let playerNames: [String]
    let firstPlayer: Int

    var playerCount: Int { playerNames.count }

    func playerName(_ player: Int) -> String {
        playerNames[player - 1]
    }

    func playerInitials(_ player: Int) -> String {
        let words = playerName(player).split(whereSeparator: { $0.isWhitespace })
        let initial = words[0].prefix(1).uppercased()
        let matchingNames = playerNames.filter { $0.prefix(1).uppercased() == initial }
        if matchingNames.count > 1, words.count > 1 {
            return initial + " " + words[1].prefix(1).uppercased()
        }
        return initial
    }

    var factionDraftOrder: [Int] {
        (0..<playerCount).map { (firstPlayer - 1 + $0) % playerCount + 1 }
    }
}

struct Faction: Identifiable, Hashable {
    let id: Int
    let name: String
    let imageName: String

    static let catalog = [
        Faction(id: 1, name: "Арбореки", imageName: "ARBOREC"),
        Faction(id: 2, name: "Баронат Летнев", imageName: "BARONY"),
        Faction(id: 3, name: "Клан Сааров", imageName: "SAAR"),
        Faction(id: 4, name: "Тлеющие с Муаата", imageName: "MUAAT"),
        Faction(id: 5, name: "Хаканские эмираты", imageName: "HACAN"),
        Faction(id: 6, name: "Федерация Сол", imageName: "SOL"),
        Faction(id: 7, name: "Призраки Креусса", imageName: "GHOSTS"),
        Faction(id: 8, name: "Психосеть Л1З1КС", imageName: "L1Z1XArt"),
        Faction(id: 9, name: "Коалиция Ментака", imageName: "MENTAK"),
        Faction(id: 10, name: "Клубок Наалу", imageName: "NAALU"),
        Faction(id: 11, name: "Некровирус", imageName: "NEKRO"),
        Faction(id: 12, name: "Сардак н’орр", imageName: "SARDAKK"),
        Faction(id: 13, name: "Жол-нарские университеты", imageName: "JOLNAR"),
        Faction(id: 14, name: "Винну", imageName: "WINNU"),
        Faction(id: 15, name: "Королевство Ззча", imageName: "XXCHA"),
        Faction(id: 16, name: "Братство Инь", imageName: "YIN"),
        Faction(id: 17, name: "Племена Иссарилов", imageName: "YSSARIL")
    ]
}

struct DraftOption: Identifiable, Hashable {
    let number: Int
    let faction: Faction

    var id: Int { number }
}

struct PlayerFaction: Identifiable, Hashable {
    let playerNumber: Int
    let faction: Faction

    var id: Int { playerNumber }
}

struct GameResult: Hashable {
    let setup: GameSetup
    let players: [PlayerFaction]
}
