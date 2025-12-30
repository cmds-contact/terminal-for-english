import SwiftUI
import SwiftTerm

enum FocusableElement: Hashable {
    case terminal
    case translationInput
}

struct MainWindowView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var translationVM = TranslationViewModel()
    @ObservedObject private var shortcutManager = KeyboardShortcutManager.shared
    @State private var terminalView: LocalProcessTerminalView?
    @State private var showingOnboarding = false
    @State private var focusedElement: FocusableElement? = .terminal

    var body: some View {
        HSplitView {
            // Terminal View
            terminalSection
                .frame(minWidth: 400)

            // Translation Sidebar (collapsible)
            if appState.isSidebarVisible {
                TranslationSidebarView(
                    viewModel: translationVM,
                    onSendToTerminal: sendToTerminal,
                    focusedElement: $focusedElement
                )
                .transition(.move(edge: .trailing))
            }
        }
        .frame(minWidth: 700, minHeight: 500)
        .id(shortcutManager.shortcutsVersion) // Force refresh when shortcuts change
        .onAppear {
            checkAPIKey()
            translationVM.setAPIKey(appState.apiKey)
            setupKeyboardMonitor()
        }
        .sheet(isPresented: $showingOnboarding) {
            OnboardingView()
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                toolbarItems
            }
        }
    }

    // MARK: - Terminal Section

    private var terminalSection: some View {
        VStack(spacing: 0) {
            TerminalContainerView(
                terminalView: $terminalView,
                onOutputReceived: { output in
                    // Handle terminal output if needed
                }
            )
        }
        .background(Color.black)
    }

    // MARK: - Toolbar Items

    @ViewBuilder
    private var toolbarItems: some View {
        Button(action: { appState.isSidebarVisible.toggle() }) {
            Image(systemName: appState.isSidebarVisible ? "sidebar.right" : "sidebar.left")
        }
        .help("Toggle Translation Sidebar (⌘⇧T)")

        Button(action: { showingOnboarding = true }) {
            Image(systemName: "gearshape")
        }
        .help("Settings")
    }

    // MARK: - Actions

    private func sendToTerminal(_ text: String) {
        terminalView?.sendCommand(text)
    }

    private func checkAPIKey() {
        if appState.apiKey.isEmpty {
            showingOnboarding = true
        }
    }

    private func setupKeyboardMonitor() {
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if handleShortcut(event: event) {
                return nil // Consume the event
            }
            return event
        }
    }

    private func handleShortcut(event: NSEvent) -> Bool {
        // Get modifiers
        var modifiers = Set<ShortcutDefinition.ModifierKey>()
        if event.modifierFlags.contains(.command) {
            modifiers.insert(.command)
        }
        if event.modifierFlags.contains(.shift) {
            modifiers.insert(.shift)
        }
        if event.modifierFlags.contains(.option) {
            modifiers.insert(.option)
        }
        if event.modifierFlags.contains(.control) {
            modifiers.insert(.control)
        }

        // Get the key
        let key = keyStringFromEvent(event)
        guard !key.isEmpty else { return false }

        // Check Focus Terminal shortcut
        let focusTerminalShortcut = shortcutManager.getShortcut(for: .focusTerminal)
        if key == focusTerminalShortcut.key && modifiers == focusTerminalShortcut.modifiers {
            focusTerminalView()
            return true
        }

        // Check Focus Translation shortcut
        let focusTranslationShortcut = shortcutManager.getShortcut(for: .focusTranslation)
        if key == focusTranslationShortcut.key && modifiers == focusTranslationShortcut.modifiers {
            focusedElement = .translationInput
            return true
        }

        return false
    }

    private func keyStringFromEvent(_ event: NSEvent) -> String {
        switch event.keyCode {
        case 36: return "return"
        case 48: return "tab"
        case 49: return "space"
        case 51: return "delete"
        case 53: return "escape"
        case 123: return "left"
        case 124: return "right"
        case 125: return "down"
        case 126: return "up"
        default:
            if let characters = event.charactersIgnoringModifiers?.lowercased(),
               !characters.isEmpty {
                return String(characters.first!)
            }
            return ""
        }
    }

    private func focusTerminalView() {
        focusedElement = .terminal
        if let terminal = terminalView {
            terminal.window?.makeFirstResponder(terminal)
        }
    }
}

// MARK: - Onboarding View

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var apiKeyInput: String = ""
    @State private var isValidating = false
    @State private var validationError: String?
    @State private var isValid = false

    var body: some View {
        VStack(spacing: 20) {
            // Header
            VStack(spacing: 8) {
                Image(systemName: "terminal.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.accentColor)

                Text("Welcome to Terminal for English")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("Enter your DeepL API key to enable translation")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 20)

            // API Key Input
            VStack(alignment: .leading, spacing: 8) {
                Text("DeepL API Key")
                    .font(.headline)

                HStack {
                    SecureField("Enter your API key", text: $apiKeyInput)
                        .textFieldStyle(.roundedBorder)

                    Button("Verify") {
                        validateAPIKey()
                    }
                    .disabled(apiKeyInput.isEmpty || isValidating)
                }

                if let error = validationError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }

                if isValid {
                    Label("API key is valid", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.green)
                }

                Link("Get a free DeepL API key →", destination: URL(string: "https://www.deepl.com/pro-api")!)
                    .font(.caption)
            }
            .padding(.horizontal, 30)

            Spacer()

            // Actions
            HStack {
                Button("Skip for now") {
                    dismiss()
                }
                .buttonStyle(.bordered)

                Spacer()

                Button("Save & Continue") {
                    appState.saveAPIKey(apiKeyInput)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(apiKeyInput.isEmpty)
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 20)
        }
        .frame(width: 450, height: 350)
        .onAppear {
            apiKeyInput = appState.apiKey
        }
    }

    private func validateAPIKey() {
        isValidating = true
        validationError = nil
        isValid = false

        Task {
            let service = DeepLService(apiKey: apiKeyInput)
            do {
                _ = try await service.getUsage()
                await MainActor.run {
                    isValid = true
                    isValidating = false
                }
            } catch {
                await MainActor.run {
                    validationError = "Invalid API key"
                    isValidating = false
                }
            }
        }
    }
}

#Preview {
    MainWindowView()
        .environmentObject(AppState())
}
