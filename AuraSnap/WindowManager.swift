import AppKit
import ApplicationServices
import CoreGraphics
import Foundation

actor WindowManager {
    enum WindowManagerError: LocalizedError {
        case accessibilityDenied
        case missingFrontmostApplication
        case missingWindow
        case missingScreen
        case unreadableFrame
        case unsupportedWindow
        case axFailure(AXError)

        var errorDescription: String? {
            switch self {
            case .accessibilityDenied:
                "AuraSnap needs Accessibility access before it can move other apps."
            case .missingFrontmostApplication:
                "No active application was available to snap."
            case .missingWindow:
                "The active application does not expose a focused window."
            case .missingScreen:
                "AuraSnap could not determine which display owns the focused window."
            case .unreadableFrame:
                "AuraSnap could not read the focused window frame."
            case .unsupportedWindow:
                "The focused window does not allow move or resize operations."
            case .axFailure(let error):
                "Accessibility returned \(error.rawValue) while applying the snap."
            }
        }
    }

    private let historyStore: LayoutHistoryStore
    
    init(historyStore: LayoutHistoryStore) {
        self.historyStore = historyStore
    }

    func snapFrontmostWindow(using command: SnapCommand) async throws -> LayoutHistoryEntry {
        let isTrusted = await MainActor.run {
            AccessibilityAuthorizer.isTrusted(prompt: false)
        }

        guard isTrusted else {
            throw WindowManagerError.accessibilityDenied
        }

        guard let application = await MainActor.run(body: { NSWorkspace.shared.frontmostApplication }) else {
            throw WindowManagerError.missingFrontmostApplication
        }

        let appElement = AXUIElementCreateApplication(application.processIdentifier)
        let windowElement = try focusedWindow(for: appElement)
        try ensureWindowIsSettable(windowElement)

        let originalFrame = try frame(for: windowElement)
        guard let visibleFrame = await MainActor.run(body: { LayoutEngine.visibleFrame(for: originalFrame) }) else {
            throw WindowManagerError.missingScreen
        }

        let gapSize = CGFloat(UserDefaults.standard.double(forKey: AppStorageKeys.gapSize))
        let targetFrame = LayoutEngine.targetFrame(for: command, visibleFrame: visibleFrame, gapSize: gapSize)
        try set(frame: targetFrame, for: windowElement)

        let entry = LayoutHistoryEntry(
            applicationName: application.localizedName ?? application.bundleIdentifier ?? "Unknown App",
            bundleIdentifier: application.bundleIdentifier,
            command: command,
            originalFrame: originalFrame,
            targetFrame: targetFrame
        )

        await historyStore.record(entry)
        return entry
    }

    private func focusedWindow(for application: AXUIElement) throws -> AXUIElement {
        if let window = try copyWindowAttribute(kAXFocusedWindowAttribute as CFString, from: application) {
            return window
        }

        if let window = try copyWindowAttribute(kAXMainWindowAttribute as CFString, from: application) {
            return window
        }

        throw WindowManagerError.missingWindow
    }

    private func copyWindowAttribute(_ attribute: CFString, from element: AXUIElement) throws -> AXUIElement? {
        var value: CFTypeRef?
        let error = AXUIElementCopyAttributeValue(element, attribute, &value)

        switch error {
        case .success:
            guard
                let value,
                CFGetTypeID(value) == AXUIElementGetTypeID()
            else {
                throw WindowManagerError.missingWindow
            }

            return unsafeDowncast(value, to: AXUIElement.self)

        case .noValue:
            return nil

        default:
            throw WindowManagerError.axFailure(error)
        }
    }

    private func ensureWindowIsSettable(_ window: AXUIElement) throws {
        var canSetPosition = DarwinBoolean(false)
        var canSetSize = DarwinBoolean(false)

        let positionError = AXUIElementIsAttributeSettable(window, kAXPositionAttribute as CFString, &canSetPosition)
        let sizeError = AXUIElementIsAttributeSettable(window, kAXSizeAttribute as CFString, &canSetSize)

        guard positionError == .success, sizeError == .success else {
            throw WindowManagerError.axFailure(positionError == .success ? sizeError : positionError)
        }

        guard canSetPosition.boolValue, canSetSize.boolValue else {
            throw WindowManagerError.unsupportedWindow
        }
    }

    private func frame(for window: AXUIElement) throws -> CGRect {
        guard
            let position = try pointAttribute(kAXPositionAttribute as CFString, from: window),
            let size = try sizeAttribute(kAXSizeAttribute as CFString, from: window)
        else {
            throw WindowManagerError.unreadableFrame
        }

        return CGRect(origin: position, size: size)
    }

    private func pointAttribute(_ attribute: CFString, from element: AXUIElement) throws -> CGPoint? {
        var value: CFTypeRef?
        let error = AXUIElementCopyAttributeValue(element, attribute, &value)

        switch error {
        case .success:
            guard
                let value,
                CFGetTypeID(value) == AXValueGetTypeID()
            else {
                return nil
            }

            let axValue = unsafeDowncast(value, to: AXValue.self)
            var point = CGPoint.zero
            guard AXValueGetValue(axValue, .cgPoint, &point) else {
                return nil
            }

            return point

        case .noValue:
            return nil

        default:
            throw WindowManagerError.axFailure(error)
        }
    }

    private func sizeAttribute(_ attribute: CFString, from element: AXUIElement) throws -> CGSize? {
        var value: CFTypeRef?
        let error = AXUIElementCopyAttributeValue(element, attribute, &value)

        switch error {
        case .success:
            guard
                let value,
                CFGetTypeID(value) == AXValueGetTypeID()
            else {
                return nil
            }

            let axValue = unsafeDowncast(value, to: AXValue.self)
            var size = CGSize.zero
            guard AXValueGetValue(axValue, .cgSize, &size) else {
                return nil
            }

            return size

        case .noValue:
            return nil

        default:
            throw WindowManagerError.axFailure(error)
        }
    }

    private func set(frame: CGRect, for window: AXUIElement) throws {
        var origin = frame.origin
        guard let positionValue = AXValueCreate(.cgPoint, &origin) else {
            throw WindowManagerError.unreadableFrame
        }

        let positionError = AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, positionValue)
        guard positionError == .success else {
            throw WindowManagerError.axFailure(positionError)
        }

        var size = frame.size
        guard let sizeValue = AXValueCreate(.cgSize, &size) else {
            throw WindowManagerError.unreadableFrame
        }

        let sizeError = AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, sizeValue)
        guard sizeError == .success else {
            throw WindowManagerError.axFailure(sizeError)
        }
    }
}
