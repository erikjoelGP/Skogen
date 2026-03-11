import SwiftUI

@main
struct SkogenApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var credentialsService = CredentialsService.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(credentialsService)
                .frame(minWidth: 900, minHeight: 600)
        }
        .defaultSize(width: 1200, height: 800)
        .commands {
            CommandGroup(after: .appSettings) {
                Button("Settings…") {
                    appState.showSettings = true
                }
                .keyboardShortcut(",", modifiers: .command)
            }
        }

        Settings {
            SettingsView()
                .environmentObject(credentialsService)
                .environmentObject(appState)
        }
    }
}
