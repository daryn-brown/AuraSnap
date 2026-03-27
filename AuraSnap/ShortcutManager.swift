import AppKit
import Carbon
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
    private struct HotKeyRegistration {
        let command: SnapCommand
        let keyCode: UInt32
        let modifiers: UInt32
    }

    private static let hotKeySignature = OSType(UInt32(ascii: "A") << 24 | UInt32(ascii: "U") << 16 | UInt32(ascii: "R") << 8 | UInt32(ascii: "A"))

    private let dispatcher: ShortcutDispatcher
    private var registrations: [UInt32: SnapCommand] = [:]
    private var hotKeyRefs: [EventHotKeyRef] = []
    private var eventHandlerRef: EventHandlerRef?

    init(onCommand: @escaping @Sendable (SnapCommand) async -> Void) {
        dispatcher = ShortcutDispatcher(onCommand: onCommand)
    }

    func start() {
        guard eventHandlerRef == nil, hotKeyRefs.isEmpty else {
            return
        }

        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, userData in
                guard
                    let userData,
                    let event
                else {
                    return OSStatus(eventNotHandledErr)
                }

                let manager = Unmanaged<ShortcutManager>.fromOpaque(userData).takeUnretainedValue()
                return manager.handleHotKeyEvent(event)
            },
            1,
            &eventType,
            Unmanaged.passUnretained(self).toOpaque(),
            &eventHandlerRef
        )

        guard status == noErr else {
            return
        }

        for (index, registration) in Self.hotKeyRegistrations.enumerated() {
            let hotKeyID = EventHotKeyID(signature: Self.hotKeySignature, id: UInt32(index + 1))
            var hotKeyRef: EventHotKeyRef?
            let registrationStatus = RegisterEventHotKey(
                registration.keyCode,
                registration.modifiers,
                hotKeyID,
                GetApplicationEventTarget(),
                0,
                &hotKeyRef
            )

            guard registrationStatus == noErr, let hotKeyRef else {
                continue
            }

            hotKeyRefs.append(hotKeyRef)
            registrations[hotKeyID.id] = registration.command
        }
    }

    func stop() {
        for hotKeyRef in hotKeyRefs {
            UnregisterEventHotKey(hotKeyRef)
        }

        hotKeyRefs.removeAll()
        registrations.removeAll()

        if let eventHandlerRef {
            RemoveEventHandler(eventHandlerRef)
            self.eventHandlerRef = nil
        }
    }

    private func handleHotKeyEvent(_ event: EventRef) -> OSStatus {
        var hotKeyID = EventHotKeyID()
        let status = withUnsafeMutablePointer(to: &hotKeyID) { hotKeyIDPointer in
            GetEventParameter(
                event,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                hotKeyIDPointer
            )
        }

        guard status == noErr, hotKeyID.signature == Self.hotKeySignature, let command = registrations[hotKeyID.id] else {
            return status
        }

        Task(priority: .userInitiated) { [dispatcher] in
            await dispatcher.dispatch(command)
        }

        return noErr
    }

    private static let hotKeyRegistrations: [HotKeyRegistration] = [
        HotKeyRegistration(command: .leftHalf, keyCode: 123, modifiers: UInt32(cmdKey | optionKey)),
        HotKeyRegistration(command: .rightHalf, keyCode: 124, modifiers: UInt32(cmdKey | optionKey)),
        HotKeyRegistration(command: .bottomHalf, keyCode: 125, modifiers: UInt32(cmdKey | optionKey)),
        HotKeyRegistration(command: .topHalf, keyCode: 126, modifiers: UInt32(cmdKey | optionKey)),
        HotKeyRegistration(command: .topLeftQuarter, keyCode: 123, modifiers: UInt32(cmdKey | optionKey | shiftKey)),
        HotKeyRegistration(command: .bottomRightQuarter, keyCode: 124, modifiers: UInt32(cmdKey | optionKey | shiftKey)),
        HotKeyRegistration(command: .bottomLeftQuarter, keyCode: 125, modifiers: UInt32(cmdKey | optionKey | shiftKey)),
        HotKeyRegistration(command: .topRightQuarter, keyCode: 126, modifiers: UInt32(cmdKey | optionKey | shiftKey)),
        HotKeyRegistration(command: .maximize, keyCode: 36, modifiers: UInt32(cmdKey | optionKey)),
        HotKeyRegistration(command: .centered, keyCode: 8, modifiers: UInt32(cmdKey | optionKey)),
        HotKeyRegistration(command: .restore, keyCode: 6, modifiers: UInt32(cmdKey | optionKey)),
    ]
}

private extension UInt32 {
    init(ascii character: Character) {
        self = character.unicodeScalars.first?.value ?? 0
    }
}
