import SwiftUI

struct SafetyView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("If your cursor disappears, use one of these options:")
                .font(.subheadline)

            HStack(spacing: 12) {
                Button("Restore Cursor") {
                    CursorLumeController.shared.emergencyRestore()
                }
                .controlSize(.large)

                Button("Open System Settings") {
                    PermissionsManager.shared.openSystemSettingsPrivacy()
                }
                .controlSize(.large)
            }

            Text("Emergency shortcut (menu only): Click the menu bar icon and choose Emergency Restore Cursor, or press Cmd+R in the menu.")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("Known Limitations")
                .font(.subheadline)
                .padding(.top, 8)

            Text("CursorLume uses a visual overlay. The native cursor may still appear in secure contexts such as password dialogs, login screens, Screen Sharing, some fullscreen apps, and games.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
