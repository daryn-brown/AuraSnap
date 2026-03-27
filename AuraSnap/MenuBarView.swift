import SwiftUI

struct MenuBarView: View {
    @ObservedObject var controller: AppController
    @AppStorage(AppStorageKeys.gapSize) private var gapSize = 0.0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Label(
                        controller.accessibilityAuthorized ? "Accessibility Ready" : "Accessibility Required",
                        systemImage: controller.accessibilityAuthorized ? "checkmark.shield" : "exclamationmark.shield"
                    )
                    .font(.headline)

                    Text(controller.statusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if let lastLayoutSummary = controller.lastLayoutSummary {
                        Text(lastLayoutSummary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                HStack(spacing: 8) {
                    Button("Grant Access") {
                        controller.requestAccessibilityAuthorization()
                    }

                    Button("Open Settings") {
                        controller.openAccessibilitySettings()
                    }
                }

                if let accessibilityHelpText = controller.accessibilityHelpText, !controller.accessibilityAuthorized {
                    Text(accessibilityHelpText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Text("Gap: \(Int(gapSize)) px")
                    .font(.subheadline)

                SnapCommandRowsView(
                    controller: controller,
                    commands: SnapCommand.halfCommands,
                    title: "Half Layouts",
                    subtitle: "Use Command + Option with the arrow keys."
                )

                SnapCommandRowsView(
                    controller: controller,
                    commands: SnapCommand.quarterCommands,
                    title: "Quarter Layouts",
                    subtitle: "Add Shift to reach the four corners."
                )

                SnapCommandRowsView(
                    controller: controller,
                    commands: SnapCommand.utilityCommands,
                    title: "Utility Actions",
                    subtitle: "Maximize, center, or restore the last snap."
                )

                if !controller.canRestore {
                    Text("Restore becomes available after the first successful snap.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Divider()

                HStack {
                    SettingsLink {
                        Label("Preferences", systemImage: "gearshape")
                    }

                    Spacer()

                    Button("Quit") {
                        controller.terminate()
                    }
                }
            }
            .padding(14)
        }
        .frame(width: 360, height: 520)
        .onAppear {
            controller.refreshAccessibilityAuthorization()
        }
    }
}
