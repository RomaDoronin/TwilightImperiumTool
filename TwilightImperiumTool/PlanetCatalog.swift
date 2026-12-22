struct Planet {
    let name: String
    let trait: String
    let resources: Int
    let influence: Int
    let specialty: String

    init(_ name: String, _ trait: String, _ resources: Int, _ influence: Int, _ specialty: String = "—") {
        self.name = name
        self.trait = trait
        self.resources = resources
        self.influence = influence
        self.specialty = specialty
    }
}

struct HomeSystem {
    let faction: String
    let planets: String
    let resources: [Int]
    let influence: [Int]

    init(_ faction: String, _ planets: String, _ resources: [Int], _ influence: [Int]) {
        self.faction = faction
        self.planets = planets
        self.resources = resources
        self.influence = influence
    }

    var totalResources: Int { resources.reduce(0, +) }
    var totalInfluence: Int { influence.reduce(0, +) }
}

enum PlanetCatalog {
    static let nonHome: [Planet] = [
        .init("Mecatol Rex", "—", 1, 6),
        .init("Wellon", "Industrial", 1, 2, "Yellow"),
        .init("Vefut II", "Hazardous", 2, 2),
        .init("Thibah", "Industrial", 1, 1, "Blue"),
        .init("Tar'Mann", "Industrial", 1, 1, "Green"),
        .init("Saudor", "Industrial", 2, 2),
        .init("Mehar Xull", "Hazardous", 1, 3, "Red"),
        .init("Lodor", "Cultural", 3, 1),
        .init("Quann", "Cultural", 2, 1),
        .init("New Albion", "Industrial", 1, 1, "Green"),
        .init("Starpoint", "Hazardous", 3, 1),
        .init("Tequ'Ran", "Hazardous", 2, 0),
        .init("Torkan", "Cultural", 0, 3),
        .init("Qucen'n", "Industrial", 1, 2),
        .init("Rarron", "Cultural", 0, 3),
        .init("Mellon", "Cultural", 0, 2),
        .init("Zohbat", "Hazardous", 3, 1),
        .init("Lazar", "Industrial", 1, 0, "Yellow"),
        .init("Sakulag", "Hazardous", 2, 1),
        .init("Dal Bootha", "Cultural", 0, 2),
        .init("Xxehan", "Cultural", 1, 1),
        .init("Corneeq", "Cultural", 1, 2),
        .init("Resculon", "Cultural", 2, 0),
        .init("Centauri", "Cultural", 1, 3),
        .init("Gral", "Industrial", 1, 1, "Blue"),
        .init("Bereg", "Hazardous", 3, 1),
        .init("Lirta IV", "Hazardous", 2, 3),
        .init("Arnor", "Industrial", 2, 1),
        .init("Lor", "Industrial", 1, 2),
        .init("Arinam", "Industrial", 1, 2),
        .init("Meer", "Hazardous", 0, 4, "Red"),
        .init("Abyz", "Hazardous", 3, 0),
        .init("Fria", "Hazardous", 2, 0),
    ]

    static let home: [HomeSystem] = [
        .init("The Arborec", "Nestphar", [3], [2]),
        .init("The Barony of Letnev", "Arc Prime / Wren Terra", [4, 2], [0, 1]),
        .init("The Clan of Saar", "Lisis II / Ragh", [1, 2], [0, 1]),
        .init("The Embers of Muaat", "Muaat", [4], [1]),
        .init("The Emirates of Hacan", "Arretze / Hercant / Kamdorn", [2, 1, 0], [0, 1, 1]),
        .init("The Federation of Sol", "Jord", [4], [2]),
        .init("The Ghosts of Creuss", "Creuss", [4], [2]),
        .init("The L1Z1X Mindnet", "[0.0.0]", [5], [0]),
        .init("The Mentak Coalition", "Moll Primus", [4], [1]),
        .init("The Naalu Collective", "Maaluuk / Druaa", [0, 3], [2, 1]),
        .init("The Nekro Virus", "Mordai II", [4], [0]),
        .init("Sardakk N'orr", "Tren'Lak / Quinarra", [1, 3], [0, 1]),
        .init("The Universities of Jol-Nar", "Jol / Nar", [1, 2], [2, 3]),
        .init("The Winnu", "Winnu", [3], [4]),
        .init("The Yin Brotherhood", "Darien", [4], [4]),
        .init("The Yssaril Tribes", "Retillion / Shalloq", [2, 2], [3, 1]),
        .init("The Xxcha Kingdom", "Archon Ren / Archon Tau", [2, 1], [3, 1]),
    ]
}
