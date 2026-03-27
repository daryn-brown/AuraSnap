import SwiftUI

@main
struct AuraSnapApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("AuraSnap", systemImage: "rectangle.split.2x1") {
            MenuBarView(controller: appDelegate.controller)
        }
        .menuBarExtraStyle(.window)

        Settings {
            ContentView(controller: appDelegate.controller)
        }
    }
}
