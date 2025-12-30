import Foundation

struct TranslationEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let sourceText: String
    let translatedText: String
    let sourceLanguage: String
    let targetLanguage: String
    let timestamp: Date

    init(
        id: UUID = UUID(),
        sourceText: String,
        translatedText: String,
        sourceLanguage: String,
        targetLanguage: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.sourceText = sourceText
        self.translatedText = translatedText
        self.sourceLanguage = sourceLanguage
        self.targetLanguage = targetLanguage
        self.timestamp = timestamp
    }
}

enum TranslationDirection: String, CaseIterable, Identifiable {
    case koreanToEnglish = "ko_en"
    case englishToKorean = "en_ko"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .koreanToEnglish: return "KO → EN"
        case .englishToKorean: return "EN → KO"
        }
    }

    var sourceLang: DeepLService.LanguageCode {
        switch self {
        case .koreanToEnglish: return .korean
        case .englishToKorean: return .english
        }
    }

    var targetLang: DeepLService.LanguageCode {
        switch self {
        case .koreanToEnglish: return .englishUS
        case .englishToKorean: return .korean
        }
    }

    mutating func toggle() {
        self = self == .koreanToEnglish ? .englishToKorean : .koreanToEnglish
    }
}
