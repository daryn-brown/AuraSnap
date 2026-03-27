import AppKit
import Combine
import Foundation

@MainActor
final class AppController: ObservableObject {
    @Published private(set) var accessibilityAuthorized = false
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
            lastLayoutSummary = await historyStore.latestEntry()?.summary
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

    func terminate() {
        NSApp.terminate(nil)
    }

    private func perform(_ command: SnapCommand) async {
        statusMessage = "Snapping \(command.title)..."

        do {
            let entry = try await windowManager.snapFrontmostWindow(using: command)
            accessibilityAuthorized = true
            lastLayoutSummary = entry.summary
            statusMessage = "Applied \(command.title) to \(entry.applicationName)."
        } catch let error as WindowManager.WindowManagerError {
            if case .accessibilityDenied = error {
                accessibilityAuthorized = false
            }

            statusMessage = error.errorDescription ?? "AuraSnap could not complete the snap."
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}
