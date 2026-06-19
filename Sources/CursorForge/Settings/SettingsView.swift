import SwiftUI

struct SettingsView: View {
    @ObservedObject private var settings = AppSettings.shared
    @ObservedObject private var themeStore = CursorThemeStore.shared
    @ObservedObject private var controller = CursorLumeController.shared

    var body: some View {
        Form {
            Section {
                Toggle("Enable CursorLume on launch", isOn: $settings.enableOnLaunch)
                Toggle("Show click effects", isOn: Binding(
                    get: { settings.showClickEffects },
                    set: { controller.updateClickEffectsSetting($0) }
                ))
                Toggle("Show cursor trail", isOn: $settings.showCursorTrail)
                Toggle("Reduce motion", isOn: $settings.reduceMotion)
            } header: {
                Text("General")
                    .font(.headline)
            }

            Section {
                ThemePickerView()

                VStack(alignment: .leading) {
                    Text("Cursor Size: \(Int(themeStore.currentTheme.size)) px")
                    Slider(
                        value: Binding(
                            get: { themeStore.currentTheme.size },
                            set: { themeStore.updateSize($0) }
                        ),
                        in: 8...128,
                        step: 1
                    )
                }
            } header: {
                Text("Appearance")
                    .font(.headline)
            }

            Section {
                SafetyView()
            } header: {
                Text("Safety")
                    .font(.headline)
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(minWidth: 440, minHeight: 480)
    }
}
