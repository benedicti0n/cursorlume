import SwiftUI

struct ThemePickerView: View {
    @ObservedObject private var themeStore = CursorThemeStore.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Cursor Theme")
                .font(.subheadline)

            Picker("Theme", selection: Binding(
                get: { themeStore.currentTheme.id },
                set: { themeStore.selectTheme(id: $0) }
            )) {
                ForEach(themeStore.builtInThemes) { theme in
                    HStack {
                        Text(theme.name)
                        if theme.spriteSheet != nil {
                            Text("(sprite)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .tag(theme.id)
                }
            }
            .pickerStyle(.menu)
        }
    }
}
