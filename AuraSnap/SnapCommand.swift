import AppKit
import Foundation

enum SnapCommand: String, CaseIterable, Codable, Sendable, Identifiable {
    case leftHalf
    case rightHalf
    case topHalf
    case bottomHalf
    case topLeftQuarter
    case topRightQuarter
    case bottomLeftQuarter
    case bottomRightQuarter
    case maximize
    case centered
    case restore

    nonisolated var id: String { rawValue }

    nonisolated static let halfCommands: [SnapCommand] = [
        .leftHalf,
        .rightHalf,
        .topHalf,
        .bottomHalf,
    ]

    nonisolated static let quarterCommands: [SnapCommand] = [
        .topLeftQuarter,
        .topRightQuarter,
        .bottomLeftQuarter,
        .bottomRightQuarter,
    ]

    nonisolated static let utilityCommands: [SnapCommand] = [
        .maximize,
        .centered,
        .restore,
    ]

    nonisolated init?(keyCode: UInt16, modifierFlags: NSEvent.ModifierFlags.RawValue) {
        let relevantFlags = NSEvent.ModifierFlags(rawValue: modifierFlags).intersection([.command, .option, .control, .shift])

        switch (keyCode, relevantFlags) {
        case (123, [.command, .option]):
            self = .leftHalf
        case (124, [.command, .option]):
            self = .rightHalf
        case (125, [.command, .option]):
            self = .bottomHalf
        case (126, [.command, .option]):
            self = .topHalf
        case (123, [.command, .option, .shift]):
            self = .topLeftQuarter
        case (124, [.command, .option, .shift]):
            self = .bottomRightQuarter
        case (125, [.command, .option, .shift]):
            self = .bottomLeftQuarter
        case (126, [.command, .option, .shift]):
            self = .topRightQuarter
        case (36, [.command, .option]):
            self = .maximize
        case (8, [.command, .option]):
            self = .centered
        case (6, [.command, .option]):
            self = .restore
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
        case .topLeftQuarter:
            "Top Left Quarter"
        case .topRightQuarter:
            "Top Right Quarter"
        case .bottomLeftQuarter:
            "Bottom Left Quarter"
        case .bottomRightQuarter:
            "Bottom Right Quarter"
        case .maximize:
            "Maximize"
        case .centered:
            "Centered 70%"
        case .restore:
            "Restore Last Snap"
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
        case .topLeftQuarter:
            "arrow.up.left"
        case .topRightQuarter:
            "arrow.up.right"
        case .bottomLeftQuarter:
            "arrow.down.left"
        case .bottomRightQuarter:
            "arrow.down.right"
        case .maximize:
            "arrow.up.left.and.arrow.down.right"
        case .centered:
            "smallcircle.filled.circle"
        case .restore:
            "arrow.uturn.backward"
        }
    }

    nonisolated var shortcutDescription: String {
        switch self {
        case .leftHalf:
            "Cmd+Opt+Left"
        case .rightHalf:
            "Cmd+Opt+Right"
        case .topHalf:
            "Cmd+Opt+Up"
        case .bottomHalf:
            "Cmd+Opt+Down"
        case .topLeftQuarter:
            "Cmd+Opt+Shift+Left"
        case .topRightQuarter:
            "Cmd+Opt+Shift+Up"
        case .bottomLeftQuarter:
            "Cmd+Opt+Shift+Down"
        case .bottomRightQuarter:
            "Cmd+Opt+Shift+Right"
        case .maximize:
            "Cmd+Opt+Return"
        case .centered:
            "Cmd+Opt+C"
        case .restore:
            "Cmd+Opt+Z"
        }
    }
}
