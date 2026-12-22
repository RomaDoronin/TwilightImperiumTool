import SwiftUI

enum GameStyle {
    static let accent = Color(red: 1, green: 0.78, blue: 0.40)
    static let surface = Color(red: 0.09, green: 0.13, blue: 0.22)
    static let border = Color.white.opacity(0.17)
}

struct GameScreen<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(title)
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)

                content
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 32)
            .frame(maxWidth: .infinity)
        }
        .background {
            LinearGradient(
                colors: [Color(red: 0.12, green: 0.17, blue: 0.29), Color(red: 0.03, green: 0.05, blue: 0.10)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct GameActionButton: View {
    @Environment(\.isEnabled) private var isEnabled

    let title: LocalizedStringKey
    let action: () -> Void

    init(_ title: LocalizedStringKey, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(isEnabled ? Color.black : Color.secondary)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(isEnabled ? GameStyle.accent : GameStyle.surface, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}
