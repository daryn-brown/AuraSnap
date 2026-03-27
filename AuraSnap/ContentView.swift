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

                Text("Global shortcut: Command + Option + Arrow Keys")
                    .font(.caption)
                    .foregroundStyle(.secondary)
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
            }

            Section("Manual Test") {
                HStack {
                    ForEach(SnapCommand.allCases) { command in
                        Button(command.title) {
                            controller.trigger(command)
                        }
                        .disabled(!controller.accessibilityAuthorized)
                    }
                }
            }

            if let lastLayoutSummary = controller.lastLayoutSummary {
                Section("Last Snap") {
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
        .frame(minWidth: 480, minHeight: 360)
    }
}
