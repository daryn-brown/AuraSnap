import SwiftUI

struct SnapCommandRowsView: View {
    @ObservedObject var controller: AppController
    let commands: [SnapCommand]
    var title: String? = nil
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title)
                    .font(.headline)
            }

            if let subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(commands) { command in
                HStack(spacing: 12) {
                    Button {
                        controller.trigger(command)
                    } label: {
                        Label(command.title, systemImage: command.symbolName)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .disabled(!controller.isCommandEnabled(command))
                    .buttonStyle(.borderless)

                    Text(command.shortcutDescription)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 2)
            }
        }
    }
}
