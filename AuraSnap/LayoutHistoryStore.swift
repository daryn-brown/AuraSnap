import CoreGraphics
import Foundation

struct LayoutHistoryEntry: Codable, Sendable, Identifiable {
    struct FrameSnapshot: Codable, Sendable {
        let x: Double
        let y: Double
        let width: Double
        let height: Double

        nonisolated init(_ rect: CGRect) {
            x = rect.origin.x
            y = rect.origin.y
            width = rect.size.width
            height = rect.size.height
        }

        nonisolated var rect: CGRect {
            CGRect(x: x, y: y, width: width, height: height)
        }
    }

    let id: UUID
    let applicationName: String
    let bundleIdentifier: String?
    let command: SnapCommand
    let originalFrame: FrameSnapshot
    let targetFrame: FrameSnapshot
    let recordedAt: Date

    nonisolated init(
        id: UUID = UUID(),
        applicationName: String,
        bundleIdentifier: String?,
        command: SnapCommand,
        originalFrame: CGRect,
        targetFrame: CGRect,
        recordedAt: Date = Date()
    ) {
        self.id = id
        self.applicationName = applicationName
        self.bundleIdentifier = bundleIdentifier
        self.command = command
        self.originalFrame = FrameSnapshot(originalFrame)
        self.targetFrame = FrameSnapshot(targetFrame)
        self.recordedAt = recordedAt
    }

    nonisolated var summary: String {
        "\(applicationName) -> \(command.title)"
    }
}

actor LayoutHistoryStore {
    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let historyLimit = 20

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func latestEntry() -> LayoutHistoryEntry? {
        loadEntries().first
    }

    func record(_ entry: LayoutHistoryEntry) {
        var entries = loadEntries()
        entries.insert(entry, at: 0)
        if entries.count > historyLimit {
            entries.removeLast(entries.count - historyLimit)
        }

        saveEntries(entries)
    }

    func removeEntry(id: UUID) {
        let entries = loadEntries().filter { $0.id != id }
        saveEntries(entries)
    }

    private func loadEntries() -> [LayoutHistoryEntry] {
        guard
            let data = defaults.data(forKey: AppStorageKeys.layoutHistory),
            let entries = try? decoder.decode([LayoutHistoryEntry].self, from: data)
        else {
            return []
        }

        return entries
    }

    private func saveEntries(_ entries: [LayoutHistoryEntry]) {
        guard let encoded = try? encoder.encode(entries) else {
            return
        }

        defaults.set(encoded, forKey: AppStorageKeys.layoutHistory)
    }
}
