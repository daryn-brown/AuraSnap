import AppKit
import ApplicationServices
import Foundation

enum AccessibilityAuthorizer {
    @MainActor
    static func isTrusted() -> Bool {
        AXIsProcessTrusted()
    }

    @MainActor
    static func requestAuthorization() -> Bool {
        let promptKey = "AXTrustedCheckOptionPrompt" as CFString
        let options = [promptKey: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    @MainActor
    static func openSystemSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
            return
        }

        NSWorkspace.shared.open(url)
    }

    static func developmentAccessNote() -> String? {
        let bundlePath = Bundle.main.bundleURL.path
        let isEphemeralBuild =
            bundlePath.contains("/DerivedData/")
            || bundlePath.hasPrefix("/tmp/")
            || bundlePath.hasPrefix("/private/tmp/")

        guard isEphemeralBuild else {
            return nil
        }

        return "This development build is running from a temporary Xcode build folder. If macOS still says access is missing, remove the older AuraSnap entry in Accessibility settings and re-enable the currently running build."
    }
}
