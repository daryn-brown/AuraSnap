import AppKit
import Combine
import Foundation

@MainActor
final class AppController: ObservableObject {
    @Published private(set) var accessibilityAuthorized = false
    @Published private(set) var canRestore = false
    @Published private(set) var statusMessage = "Idle"
    @Published private(set) var lastLayoutSummary: String?

    private let historyStore: LayoutHistoryStore
    private let windowManager: WindowManager
    private lazy var shortcutManager = ShortcutManager { [weak self] command in
        guard let self else {
            return
        }

        await self.perform(command)
    }

    init(
        historyStore: LayoutHistoryStore = LayoutHistoryStore(),
        defaults: UserDefaults = .standard
    ) {
        self.historyStore = historyStore
        self.windowManager = WindowManager(historyStore: historyStore)

        defaults.register(defaults: [
            AppStorageKeys.gapSize: 0.0,
        ])
    }

    func start() {
        shortcutManager.start()
        refreshAccessibilityAuthorization()

        Task {
            await refreshHistoryState(updateSummaryFromHistory: true)
        }
    }

    func refreshAccessibilityAuthorization() {
        accessibilityAuthorized = AccessibilityAuthorizer.isTrusted(prompt: false)
    }

    func requestAccessibilityAuthorization() {
        accessibilityAuthorized = AccessibilityAuthorizer.isTrusted(prompt: true)
    }

    func openAccessibilitySettings() {
        AccessibilityAuthorizer.openSystemSettings()
    }

    func trigger(_ command: SnapCommand) {
        Task(priority: .userInitiated) {
            await perform(command)
        }
    }

    func isCommandEnabled(_ command: SnapCommand) -> Bool {
        guard accessibilityAuthorized else {
            return false
        }

        if command == .restore {
            return canRestore
        }

        return true
    }

    func terminate() {
        NSApp.terminate(nil)
    }

    private func perform(_ command: SnapCommand) async {
        statusMessage = inProgressMessage(for: command)

        do {
            let entry = try await windowManager.perform(command)
            accessibilityAuthorized = true
            lastLayoutSummary = summaryMessage(for: command, entry: entry)
            statusMessage = completionMessage(for: command, entry: entry)
            await refreshHistoryState(updateSummaryFromHistory: false)
        } catch let error as WindowManager.WindowManagerError {
            if case .accessibilityDenied = error {
                accessibilityAuthorized = false
            }

            statusMessage = error.errorDescription ?? "AuraSnap could not complete the snap."
            await refreshHistoryState(updateSummaryFromHistory: false)
        } catch {
            statusMessage = error.localizedDescription
            await refreshHistoryState(updateSummaryFromHistory: false)
        }
    }

    private func refreshHistoryState(updateSummaryFromHistory: Bool) async {
        let latestEntry = await historyStore.latestEntry()
        canRestore = latestEntry != nil

        if updateSummaryFromHistory {
            lastLayoutSummary = latestEntry?.summary
        }
    }

    private func inProgressMessage(for command: SnapCommand) -> String {
        if command == .restore {
            return "Restoring previous frame..."
        }

        return "Snapping \(command.title)..."
    }

    private func completionMessage(for command: SnapCommand, entry: LayoutHistoryEntry) -> String {
        if command == .restore {
            return "Restored the previous frame for \(entry.applicationName)."
        }

        return "Applied \(command.title) to \(entry.applicationName)."
    }

    private func summaryMessage(for command: SnapCommand, entry: LayoutHistoryEntry) -> String {
        if command == .restore {
            return "Restored \(entry.applicationName)"
        }

        return entry.summary
    }
}
