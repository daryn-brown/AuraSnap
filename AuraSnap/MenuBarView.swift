import SwiftUI

struct MenuBarView: View {
    @ObservedObject var controller: AppController
    @AppStorage(AppStorageKeys.gapSize) private var gapSize = 0.0

    var body: some View {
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

            VStack(alignment: .leading, spacing: 8) {
                Text("Gap: \(Int(gapSize)) px")
                    .font(.subheadline)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2), spacing: 8) {
                    ForEach(SnapCommand.allCases) { command in
                        Button {
                            controller.trigger(command)
                        } label: {
                            Label(command.title, systemImage: command.symbolName)
                                .frame(maxWidth: .infinity)
                        }
                        .disabled(!controller.accessibilityAuthorized)
                    }
                }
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
        .frame(width: 300)
    }
}
