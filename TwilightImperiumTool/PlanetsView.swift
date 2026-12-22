import SwiftUI

struct PlanetsView: View {
    private enum Tab: Hashable {
        case nonHome
        case home
    }

    @State private var tab = Tab.nonHome
    @State private var nonHomeSort = PlanetTableSort()
    @State private var homeSort = PlanetTableSort()

    var body: some View {
        GameScreen(title: "Планеты") {
            Picker("Группа планет", selection: $tab) {
                Text("Небазовые").tag(Tab.nonHome)
                Text("Домашние").tag(Tab.home)
            }
            .pickerStyle(.segmented)

            switch tab {
            case .nonHome:
                PlanetTable(rows: PlanetCatalog.nonHome, columns: [
                    .init("Название", by: \.name) { $0.name },
                    .init("Тип", by: \.trait, icons: [
                        "Cultural": "cultural",
                        "Hazardous": "hazardous",
                        "Industrial": "industrial",
                    ]),
                    .init("Рес", by: \.resources) { String($0.resources) },
                    .init("Вли", by: \.influence) { String($0.influence) },
                    .init("Спец", by: \.specialty, icons: [
                        "Blue": "tech_blue",
                        "Green": "tech_green",
                        "Red": "tech_red",
                        "Yellow": "tech_yellow",
                    ]),
                ], sort: $nonHomeSort)
            case .home:
                PlanetTable(rows: PlanetCatalog.home, columns: [
                    .init("Фракция", by: \.faction) { $0.faction },
                    .init("Домашняя планета", by: \.planets) { $0.planets },
                    .init("Ресурсы", by: \.totalResources) { $0.resources.map(String.init).joined(separator: " / ") },
                    .init("Влияние", by: \.totalInfluence) { $0.influence.map(String.init).joined(separator: " / ") },
                ], sort: $homeSort)
            }
        }
    }
}

private struct PlanetTableSort {
    var column: Int?
    var order: SortOrder = .forward

    mutating func select(_ column: Int) {
        if self.column == column {
            order = order == .forward ? .reverse : .forward
        } else {
            self.column = column
            order = .forward
        }
    }
}

private struct PlanetTableColumn<Row> {
    let title: LocalizedStringKey
    let value: (Row) -> String
    let sorted: ([Row], SortOrder) -> [Row]
    private let icons: [String: String]

    init<Value: Comparable>(
        _ title: LocalizedStringKey,
        by keyPath: KeyPath<Row, Value>,
        icons: [String: String] = [:],
        value: @escaping (Row) -> String
    ) {
        self.title = title
        self.value = value
        self.icons = icons
        sorted = { rows, order in
            rows.sorted(using: KeyPathComparator(keyPath, order: order))
        }
    }

    init(
        _ title: LocalizedStringKey,
        by keyPath: KeyPath<Row, String>,
        icons: [String: String]
    ) {
        self.init(title, by: keyPath, icons: icons) { $0[keyPath: keyPath] }
    }

    @ViewBuilder
    func cell(for row: Row) -> some View {
        let label = value(row)

        if let asset = icons[label] {
            Image(asset)
                .renderingMode(.original)
                .resizable()
                .scaledToFit()
                .frame(width: 26, height: 26)
                .accessibilityLabel(Text(label))
        } else {
            Text(label)
                .fixedSize(horizontal: true, vertical: false)
        }
    }
}

private struct PlanetTable<Row>: View {
    let rows: [Row]
    let columns: [PlanetTableColumn<Row>]
    @Binding var sort: PlanetTableSort

    private var sortedRows: [Row] {
        guard let column = sort.column else { return rows }
        return columns[column].sorted(rows, sort.order)
    }

    var body: some View {
        ScrollView(.horizontal) {
            Grid(alignment: .leading, horizontalSpacing: 0, verticalSpacing: 0) {
                GridRow {
                    ForEach(columns.indices, id: \.self) { index in
                        sortButton(index)
                    }
                }
                Divider().gridCellUnsizedAxes(.horizontal)

                ForEach(Array(sortedRows.enumerated()), id: \.offset) { _, row in
                    GridRow {
                        ForEach(columns.indices, id: \.self) { index in
                            columns[index].cell(for: row)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                        }
                    }
                    Divider().gridCellUnsizedAxes(.horizontal)
                }
            }
            .font(.subheadline)
        }
        .background(GameStyle.surface, in: RoundedRectangle(cornerRadius: 14))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func sortButton(_ index: Int) -> some View {
        let isSelected = sort.column == index
        let isAscending = sort.order == .forward

        return Button {
            sort.select(index)
        } label: {
            HStack(spacing: 5) {
                Text(columns[index].title)
                    .fontWeight(.semibold)
                Image(systemName: isSelected ? (isAscending ? "arrow.up" : "arrow.down") : "arrow.up.arrow.down")
                    .font(.caption2)
                    .accessibilityHidden(true)
            }
            .fixedSize(horizontal: true, vertical: false)
            .foregroundStyle(isSelected ? GameStyle.accent : Color.primary)
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isHeader)
        .accessibilityValue(isSelected ? (isAscending ? Text("По возрастанию") : Text("По убыванию")) : Text(""))
    }
}
