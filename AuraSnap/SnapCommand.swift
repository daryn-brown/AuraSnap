import AppKit
import Foundation

enum SnapCommand: String, CaseIterable, Codable, Sendable, Identifiable {
    case leftHalf
    case rightHalf
    case topHalf
    case bottomHalf

    nonisolated var id: String { rawValue }

    nonisolated init?(keyCode: UInt16, modifierFlags: NSEvent.ModifierFlags.RawValue) {
        let relevantFlags = NSEvent.ModifierFlags(rawValue: modifierFlags).intersection([.command, .option, .control, .shift])
        guard relevantFlags == [.command, .option] else {
            return nil
        }

        switch keyCode {
        case 123:
            self = .leftHalf
        case 124:
            self = .rightHalf
        case 125:
            self = .bottomHalf
        case 126:
            self = .topHalf
        default:
            return nil
        }
    }

    nonisolated var title: String {
        switch self {
        case .leftHalf:
            "Left Half"
        case .rightHalf:
            "Right Half"
        case .topHalf:
            "Top Half"
        case .bottomHalf:
            "Bottom Half"
        }
    }

    nonisolated var symbolName: String {
        switch self {
        case .leftHalf:
            "arrow.left.to.line.compact"
        case .rightHalf:
            "arrow.right.to.line.compact"
        case .topHalf:
            "arrow.up.to.line.compact"
        case .bottomHalf:
            "arrow.down.to.line.compact"
        }
    }
}
