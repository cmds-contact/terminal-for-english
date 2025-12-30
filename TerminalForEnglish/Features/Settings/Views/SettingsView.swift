import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab: SettingsTab = .translation

    enum SettingsTab: String, CaseIterable {
        case translation = "Translation"
        case terminal = "Terminal"
        case shortcuts = "Shortcuts"

        var icon: String {
            switch self {
            case .translation: return "character.book.closed"
            case .terminal: return "terminal"
            case .shortcuts: return "keyboard"
            }
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            TranslationSettingsView()
                .tabItem {
                    Label(SettingsTab.translation.rawValue, systemImage: SettingsTab.translation.icon)
                }
                .tag(SettingsTab.translation)

            TerminalSettingsView()
                .tabItem {
                    Label(SettingsTab.terminal.rawValue, systemImage: SettingsTab.terminal.icon)
                }
                .tag(SettingsTab.terminal)

            ShortcutsSettingsView()
                .tabItem {
                    Label(SettingsTab.shortcuts.rawValue, systemImage: SettingsTab.shortcuts.icon)
                }
                .tag(SettingsTab.shortcuts)
        }
        .frame(width: 500, height: 350)
    }
}

// MARK: - Translation Settings

struct TranslationSettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var apiKeyInput: String = ""
    @State private var isValidating = false
    @State private var validationResult: ValidationResult?
    @State private var usage: (count: Int, limit: Int)?

    enum ValidationResult {
        case valid
        case invalid(String)
    }

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text("DeepL API Key")
                        .font(.headline)

                    HStack {
                        SecureField("API Key", text: $apiKeyInput)
                            .textFieldStyle(.roundedBorder)

                        Button(action: validateAndSave) {
                            if isValidating {
                                ProgressView()
                                    .scaleEffect(0.7)
                            } else {
                                Text("Save")
                            }
                        }
                        .disabled(apiKeyInput.isEmpty || isValidating)
                    }

                    if let result = validationResult {
                        switch result {
                        case .valid:
                            Label("API key saved successfully", systemImage: "checkmark.circle.fill")
                                .foregroundColor(.green)
                                .font(.caption)
                        case .invalid(let message):
                            Label(message, systemImage: "xmark.circle.fill")
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }

                    if let usage = usage {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Usage This Month")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            ProgressView(value: Double(usage.count), total: Double(usage.limit))

                            Text("\(usage.count.formatted()) / \(usage.limit.formatted()) characters")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 8)
                    }

                    Link("Get a DeepL API key →", destination: URL(string: "https://www.deepl.com/pro-api")!)
                        .font(.caption)
                }
            }

            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Default Settings")
                        .font(.headline)

                    Toggle("Auto-detect source language", isOn: .constant(true))
                    Toggle("Show translation history", isOn: .constant(true))
                }
            }
        }
        .padding()
        .onAppear {
            apiKeyInput = appState.apiKey
            if !apiKeyInput.isEmpty {
                fetchUsage()
            }
        }
    }

    private func validateAndSave() {
        isValidating = true
        validationResult = nil

        Task {
            let service = DeepLService(apiKey: apiKeyInput)
            do {
                let usageResult = try await service.getUsage()
                await MainActor.run {
                    appState.saveAPIKey(apiKeyInput)
                    validationResult = .valid
                    usage = (usageResult.characterCount, usageResult.characterLimit)
                    isValidating = false
                }
            } catch {
                await MainActor.run {
                    validationResult = .invalid("Invalid API key")
                    isValidating = false
                }
            }
        }
    }

    private func fetchUsage() {
        Task {
            let service = DeepLService(apiKey: apiKeyInput)
            if let result = try? await service.getUsage() {
                await MainActor.run {
                    usage = (result.characterCount, result.characterLimit)
                }
            }
        }
    }
}

// MARK: - Terminal Settings

struct TerminalSettingsView: View {
    @AppStorage("terminalFontSize") private var fontSize: Double = 13
    @AppStorage("terminalShell") private var shell: String = "/bin/zsh"

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Appearance")
                        .font(.headline)

                    HStack {
                        Text("Font Size:")
                        Slider(value: $fontSize, in: 10...20, step: 1)
                        Text("\(Int(fontSize))pt")
                            .frame(width: 40)
                    }
                }
            }

            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Shell")
                        .font(.headline)

                    Picker("Default Shell:", selection: $shell) {
                        Text("zsh").tag("/bin/zsh")
                        Text("bash").tag("/bin/bash")
                        Text("fish").tag("/opt/homebrew/bin/fish")
                    }
                    .pickerStyle(.menu)
                }
            }
        }
        .padding()
    }
}

// MARK: - Shortcuts Settings

struct ShortcutsSettingsView: View {
    var body: some View {
        Form {
            Section {
                Text("Keyboard Shortcuts")
                    .font(.headline)

                VStack(alignment: .leading, spacing: 8) {
                    ShortcutRow(action: "Toggle Sidebar", shortcut: "⌘⇧T")
                    ShortcutRow(action: "Translate & Send", shortcut: "⌘↩")
                    ShortcutRow(action: "Copy Translation", shortcut: "⌘⇧C")
                    ShortcutRow(action: "Switch Direction", shortcut: "⌘D")
                    ShortcutRow(action: "Focus Terminal", shortcut: "⌘1")
                    ShortcutRow(action: "Focus Translation", shortcut: "⌘2")
                    ShortcutRow(action: "Clear Fields", shortcut: "⌘K")
                }
            }
        }
        .padding()
    }
}

struct ShortcutRow: View {
    let action: String
    let shortcut: String

    var body: some View {
        HStack {
            Text(action)
                .foregroundColor(.primary)
            Spacer()
            Text(shortcut)
                .font(.system(.body, design: .monospaced))
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(4)
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
}
