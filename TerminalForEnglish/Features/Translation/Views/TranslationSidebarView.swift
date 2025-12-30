import SwiftUI

struct TranslationSidebarView: View {
    @ObservedObject var viewModel: TranslationViewModel
    @EnvironmentObject var appState: AppState
    @ObservedObject private var shortcutManager = KeyboardShortcutManager.shared
    var onSendToTerminal: ((String) -> Void)?
    @Binding var focusedElement: FocusableElement?

    @FocusState private var isInputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Header with direction toggle
            headerView

            Divider()

            // Input area
            inputSection

            // Action buttons
            actionButtons

            Divider()

            // Output area
            outputSection

            // Send to terminal button
            sendButton

            Divider()

            // History section
            historySection
        }
        .frame(minWidth: 280, maxWidth: 350)
        .background(Color(NSColor.controlBackgroundColor))
        .id(shortcutManager.shortcutsVersion) // Force refresh when shortcuts change
        .onAppear {
            viewModel.setAPIKey(appState.apiKey)
        }
        .onChange(of: appState.apiKey) { newValue in
            viewModel.setAPIKey(newValue)
        }
        .onChange(of: focusedElement) { newValue in
            if newValue == .translationInput {
                isInputFocused = true
            }
        }
    }

    // MARK: - Header

    private var headerView: some View {
        let shortcut = shortcutManager.getShortcut(for: .switchDirection)
        return HStack {
            Text("Translation")
                .font(.headline)

            Spacer()

            Button(action: { viewModel.toggleDirection() }) {
                HStack(spacing: 4) {
                    Text(viewModel.direction.displayName)
                        .font(.system(.caption, design: .monospaced))
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.caption)
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .keyboardShortcut(shortcut.keyEquivalent, modifiers: shortcut.eventModifiers)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: - Input Section

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.direction == .koreanToEnglish ? "Korean Input:" : "English Input:")
                .font(.caption)
                .foregroundColor(.secondary)

            TextEditor(text: $viewModel.inputText)
                .font(.system(.body, design: .default))
                .frame(minHeight: 80, maxHeight: 120)
                .scrollContentBackground(.hidden)
                .background(Color(NSColor.textBackgroundColor))
                .cornerRadius(6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
                .focused($isInputFocused)
                .onChange(of: viewModel.inputText) { _ in
                    viewModel.translate()
                }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        let clearShortcut = shortcutManager.getShortcut(for: .clearFields)
        return HStack {
            Button("Clear") {
                viewModel.clear()
            }
            .keyboardShortcut(clearShortcut.keyEquivalent, modifiers: clearShortcut.eventModifiers)

            Spacer()

            if viewModel.isTranslating {
                ProgressView()
                    .scaleEffect(0.7)
                    .frame(width: 16, height: 16)
            }

            Button("Translate") {
                Task {
                    await viewModel.translateImmediately()
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.inputText.isEmpty || viewModel.isTranslating)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: - Output Section

    private var outputSection: some View {
        let copyShortcut = shortcutManager.getShortcut(for: .copyTranslation)
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(viewModel.direction == .koreanToEnglish ? "English Output:" : "Korean Output:")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                if !viewModel.outputText.isEmpty {
                    Button(action: { viewModel.copyOutput() }) {
                        Image(systemName: "doc.on.doc")
                            .font(.caption)
                    }
                    .buttonStyle(.borderless)
                    .help("Copy to clipboard")
                    .keyboardShortcut(copyShortcut.keyEquivalent, modifiers: copyShortcut.eventModifiers)
                }
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(6)
            } else {
                ScrollView {
                    Text(viewModel.outputText.isEmpty ? " " : viewModel.outputText)
                        .font(.system(.body, design: .default))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                }
                .frame(minHeight: 80, maxHeight: 120)
                .padding(8)
                .background(Color(NSColor.textBackgroundColor))
                .cornerRadius(6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    // MARK: - Send Button

    private var sendButton: some View {
        let sendShortcut = shortcutManager.getShortcut(for: .translateAndSend)
        return Button(action: {
            guard !viewModel.outputText.isEmpty else { return }
            onSendToTerminal?(viewModel.outputText)
        }) {
            HStack {
                Image(systemName: "terminal")
                Text("Send to Terminal")
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .disabled(viewModel.outputText.isEmpty)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .keyboardShortcut(sendShortcut.keyEquivalent, modifiers: sendShortcut.eventModifiers)
    }

    // MARK: - History Section

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("History")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                if !viewModel.history.isEmpty {
                    Button("Clear") {
                        viewModel.clearHistory()
                    }
                    .font(.caption)
                    .buttonStyle(.borderless)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)

            if viewModel.history.isEmpty {
                Text("No translation history")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                ScrollView {
                    LazyVStack(spacing: 4) {
                        ForEach(viewModel.history.prefix(10)) { entry in
                            HistoryRow(entry: entry)
                                .onTapGesture {
                                    viewModel.applyFromHistory(entry)
                                }
                        }
                    }
                    .padding(.horizontal, 12)
                }
                .frame(maxHeight: 150)
            }
        }
    }
}

// MARK: - History Row

struct HistoryRow: View {
    let entry: TranslationEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.sourceText)
                .font(.caption)
                .lineLimit(1)
                .foregroundColor(.primary)

            Text(entry.translatedText)
                .font(.caption2)
                .lineLimit(1)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(4)
        .contentShape(Rectangle())
    }
}
