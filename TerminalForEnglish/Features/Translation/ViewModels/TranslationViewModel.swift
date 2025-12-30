import SwiftUI
import Combine

@MainActor
class TranslationViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var outputText: String = ""
    @Published var direction: TranslationDirection = .koreanToEnglish
    @Published var isTranslating: Bool = false
    @Published var errorMessage: String?
    @Published var history: [TranslationEntry] = []

    private var debounceTask: Task<Void, Never>?
    private var deepLService: DeepLService?
    private let historyKey = "translationHistory"

    init() {
        loadHistory()
    }

    func setAPIKey(_ key: String) {
        guard !key.isEmpty else { return }
        deepLService = DeepLService(apiKey: key)
    }

    func translate() {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            outputText = ""
            return
        }

        debounceTask?.cancel()
        debounceTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000) // 300ms debounce
            guard !Task.isCancelled else { return }
            await performTranslation()
        }
    }

    func translateImmediately() async {
        debounceTask?.cancel()
        await performTranslation()
    }

    private func performTranslation() async {
        guard let service = deepLService else {
            errorMessage = "API key not configured. Please set your DeepL API key in Settings."
            return
        }

        let textToTranslate = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !textToTranslate.isEmpty else { return }

        isTranslating = true
        errorMessage = nil

        do {
            let result = try await service.translate(
                text: textToTranslate,
                sourceLang: direction.sourceLang,
                targetLang: direction.targetLang
            )

            outputText = result.translatedText

            // Add to history
            let entry = TranslationEntry(
                sourceText: textToTranslate,
                translatedText: result.translatedText,
                sourceLanguage: direction.sourceLang.rawValue,
                targetLanguage: direction.targetLang.rawValue
            )
            addToHistory(entry)

        } catch let error as DeepLService.DeepLError {
            errorMessage = error.errorDescription
            outputText = ""
        } catch {
            errorMessage = error.localizedDescription
            outputText = ""
        }

        isTranslating = false
    }

    func toggleDirection() {
        direction.toggle()
        // Swap input and output when toggling
        let temp = inputText
        inputText = outputText
        outputText = temp
    }

    func clear() {
        inputText = ""
        outputText = ""
        errorMessage = nil
    }

    func copyOutput() {
        guard !outputText.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(outputText, forType: .string)
    }

    // MARK: - History Management

    private func addToHistory(_ entry: TranslationEntry) {
        // Avoid duplicates
        if let existingIndex = history.firstIndex(where: {
            $0.sourceText == entry.sourceText && $0.targetLanguage == entry.targetLanguage
        }) {
            history.remove(at: existingIndex)
        }

        history.insert(entry, at: 0)

        // Keep only last 50 entries
        if history.count > 50 {
            history = Array(history.prefix(50))
        }

        saveHistory()
    }

    func applyFromHistory(_ entry: TranslationEntry) {
        inputText = entry.sourceText
        outputText = entry.translatedText

        if entry.sourceLanguage == "KO" {
            direction = .koreanToEnglish
        } else {
            direction = .englishToKorean
        }
    }

    func clearHistory() {
        history.removeAll()
        saveHistory()
    }

    private func loadHistory() {
        guard let data = UserDefaults.standard.data(forKey: historyKey),
              let decoded = try? JSONDecoder().decode([TranslationEntry].self, from: data) else {
            return
        }
        history = decoded
    }

    private func saveHistory() {
        guard let encoded = try? JSONEncoder().encode(history) else { return }
        UserDefaults.standard.set(encoded, forKey: historyKey)
    }
}
