import SwiftUI

struct ContentView: View {
    @ObservedObject var controller: AppController
    @AppStorage(AppStorageKeys.gapSize) private var gapSize = 0.0

    var body: some View {
        Form {
            Section("Accessibility") {
                Label(
                    controller.accessibilityAuthorized ? "AuraSnap can control windows." : "AuraSnap still needs Accessibility access.",
                    systemImage: controller.accessibilityAuthorized ? "checkmark.circle.fill" : "exclamationmark.triangle.fill"
                )

                HStack {
                    Button("Prompt for Access") {
                        controller.requestAccessibilityAuthorization()
                    }

                    Button("Open Accessibility Settings") {
                        controller.openAccessibilitySettings()
                    }

                    Button("Refresh Status") {
                        controller.refreshAccessibilityAuthorization()
                    }
                }

                Text("Use Command + Option + Arrow for halves, add Shift for quarters, Return to maximize, C to center, and Z to restore.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let accessibilityHelpText = controller.accessibilityHelpText, !controller.accessibilityAuthorized {
                    Text(accessibilityHelpText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Layout") {
                HStack {
                    Slider(value: $gapSize, in: 0...40, step: 2)
                    Text("\(Int(gapSize)) px")
                        .monospacedDigit()
                        .frame(width: 52, alignment: .trailing)
                }

                Text("Gap changes apply to the next snap and are stored with AppStorage.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if !controller.canRestore {
                    Text("Restore is enabled after AuraSnap records at least one snap in layout history.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Half Layouts") {
                SnapCommandRowsView(controller: controller, commands: SnapCommand.halfCommands)
            }

            Section("Quarter Layouts") {
                SnapCommandRowsView(controller: controller, commands: SnapCommand.quarterCommands)
            }

            Section("Utility Actions") {
                SnapCommandRowsView(controller: controller, commands: SnapCommand.utilityCommands)
            }

            if let lastLayoutSummary = controller.lastLayoutSummary {
                Section("Last Action") {
                    Text(lastLayoutSummary)
                }
            }

            Section("Runtime") {
                Text(controller.statusMessage)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding(20)
        .frame(minWidth: 560, minHeight: 520)
        .onAppear {
            controller.refreshAccessibilityAuthorization()
        }
    }
}
