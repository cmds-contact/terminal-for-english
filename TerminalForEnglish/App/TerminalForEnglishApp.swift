import SwiftUI

@main
struct TerminalForEnglishApp: App {
    @StateObject private var appState = AppState()
    @ObservedObject private var shortcutManager = KeyboardShortcutManager.shared

    var body: some Scene {
        WindowGroup {
            MainWindowView()
                .environmentObject(appState)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Terminal Tab") {
                    // TODO: Implement new tab
                }
                .keyboardShortcut("t", modifiers: .command)
            }

            CommandGroup(after: .sidebar) {
                let shortcut = shortcutManager.getShortcut(for: .toggleSidebar)
                Button("Toggle Translation Sidebar") {
                    appState.isSidebarVisible.toggle()
                }
                .keyboardShortcut(shortcut.keyEquivalent, modifiers: shortcut.eventModifiers)
            }
        }

        Settings {
            SettingsView()
                .environmentObject(appState)
        }
    }
}

@MainActor
class AppState: ObservableObject {
    @Published var isSidebarVisible: Bool = true
    @Published var apiKey: String = ""
    @Published var isAPIKeyValid: Bool = false

    init() {
        loadAPIKey()
    }

    func loadAPIKey() {
        if let key = KeychainService.shared.getAPIKey() {
            apiKey = key
            isAPIKeyValid = !key.isEmpty
        }
    }

    func saveAPIKey(_ key: String) {
        apiKey = key
        isAPIKeyValid = !key.isEmpty
        KeychainService.shared.saveAPIKey(key)
    }
}
