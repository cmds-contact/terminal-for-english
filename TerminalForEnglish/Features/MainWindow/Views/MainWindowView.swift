import SwiftUI
import SwiftTerm

struct MainWindowView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var translationVM = TranslationViewModel()
    @State private var terminalView: LocalProcessTerminalView?
    @State private var showingOnboarding = false

    var body: some View {
        HSplitView {
            // Terminal View
            terminalSection
                .frame(minWidth: 400)

            // Translation Sidebar (collapsible)
            if appState.isSidebarVisible {
                TranslationSidebarView(
                    viewModel: translationVM,
                    onSendToTerminal: sendToTerminal
                )
                .transition(.move(edge: .trailing))
            }
        }
        .frame(minWidth: 700, minHeight: 500)
        .onAppear {
            checkAPIKey()
            translationVM.setAPIKey(appState.apiKey)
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
