import Foundation

actor DeepLService {
    enum DeepLError: LocalizedError {
        case invalidAPIKey
        case rateLimitExceeded
        case quotaExceeded
        case networkError(Error)
        case invalidResponse
        case translationFailed(String)

        var errorDescription: String? {
            switch self {
            case .invalidAPIKey:
                return "Invalid DeepL API key. Please check your settings."
            case .rateLimitExceeded:
                return "API rate limit exceeded. Please wait a moment."
            case .quotaExceeded:
                return "API quota exceeded. Check your DeepL account."
            case .networkError(let error):
                return "Network error: \(error.localizedDescription)"
            case .invalidResponse:
                return "Invalid response from DeepL API."
            case .translationFailed(let message):
                return "Translation failed: \(message)"
            }
        }
    }

    enum LanguageCode: String, CaseIterable {
        case korean = "KO"
        case englishUS = "EN-US"
        case englishGB = "EN-GB"
        case english = "EN"

        var displayName: String {
            switch self {
            case .korean: return "Korean"
            case .englishUS: return "English (US)"
            case .englishGB: return "English (UK)"
            case .english: return "English"
            }
        }
    }

    struct TranslationResult {
        let translatedText: String
        let detectedSourceLang: LanguageCode?
    }

    private struct DeepLResponse: Codable {
        struct Translation: Codable {
            let detected_source_language: String?
            let text: String
        }
        let translations: [Translation]
    }

    private let apiKey: String
    private let baseURL: URL
    private let session: URLSession

    init(apiKey: String) {
        self.apiKey = apiKey
        // Free API uses api-free.deepl.com, Pro uses api.deepl.com
        let isFreeAPI = apiKey.hasSuffix(":fx")
        self.baseURL = URL(string: isFreeAPI
            ? "https://api-free.deepl.com/v2"
            : "https://api.deepl.com/v2")!

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        self.session = URLSession(configuration: config)
    }

    func translate(
        text: String,
        sourceLang: LanguageCode? = nil,
        targetLang: LanguageCode
    ) async throws -> TranslationResult {
        guard !apiKey.isEmpty else {
            throw DeepLError.invalidAPIKey
        }

        let url = baseURL.appendingPathComponent("translate")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("DeepL-Auth-Key \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var body: [String: Any] = [
            "text": [text],
            "target_lang": targetLang.rawValue
        ]

        if let sourceLang = sourceLang {
            body["source_lang"] = sourceLang.rawValue
        }

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw DeepLError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200:
            let decoded = try JSONDecoder().decode(DeepLResponse.self, from: data)
            guard let translation = decoded.translations.first else {
                throw DeepLError.invalidResponse
            }

            let detectedLang = translation.detected_source_language
                .flatMap { LanguageCode(rawValue: $0) }

            return TranslationResult(
                translatedText: translation.text,
                detectedSourceLang: detectedLang
            )

        case 401, 403:
            throw DeepLError.invalidAPIKey
        case 429:
            throw DeepLError.rateLimitExceeded
        case 456:
            throw DeepLError.quotaExceeded
        default:
            if let errorMessage = String(data: data, encoding: .utf8) {
                throw DeepLError.translationFailed(errorMessage)
            }
            throw DeepLError.invalidResponse
        }
    }

    func getUsage() async throws -> (characterCount: Int, characterLimit: Int) {
        let url = baseURL.appendingPathComponent("usage")

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("DeepL-Auth-Key \(apiKey)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw DeepLError.invalidAPIKey
        }

        struct UsageResponse: Codable {
            let character_count: Int
            let character_limit: Int
        }

        let usage = try JSONDecoder().decode(UsageResponse.self, from: data)
        return (usage.character_count, usage.character_limit)
    }
}
