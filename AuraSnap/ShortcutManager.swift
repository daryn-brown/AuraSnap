import AppKit
import Foundation

actor ShortcutDispatcher {
    private let onCommand: @Sendable (SnapCommand) async -> Void

    init(onCommand: @escaping @Sendable (SnapCommand) async -> Void) {
        self.onCommand = onCommand
    }

    func dispatch(_ command: SnapCommand) async {
        await onCommand(command)
    }
}

@MainActor
final class ShortcutManager {
    private let eventQueue = DispatchQueue(label: "com.aura.AuraSnap.shortcuts", qos: .userInitiated)
    private let dispatcher: ShortcutDispatcher
    private var monitor: Any?

    init(onCommand: @escaping @Sendable (SnapCommand) async -> Void) {
        dispatcher = ShortcutDispatcher(onCommand: onCommand)
    }

    func start() {
        guard monitor == nil else {
            return
        }

        monitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [eventQueue, dispatcher] event in
            let keyCode = event.keyCode
            let modifierFlags = event.modifierFlags.intersection(.deviceIndependentFlagsMask).rawValue

            eventQueue.async {
                guard let command = SnapCommand(keyCode: keyCode, modifierFlags: modifierFlags) else {
                    return
                }

                Task(priority: .userInitiated) {
                    await dispatcher.dispatch(command)
                }
            }
        }
    }

    func stop() {
        guard let monitor else {
            return
        }

        NSEvent.removeMonitor(monitor)
        self.monitor = nil
    }
}
