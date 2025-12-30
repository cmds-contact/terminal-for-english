import Foundation

extension String {
    /// Check if the string contains Korean characters (Hangul)
    var containsKorean: Bool {
        unicodeScalars.contains { scalar in
            // Hangul Syllables (가-힣)
            (0xAC00...0xD7AF).contains(scalar.value) ||
            // Hangul Jamo (ㄱ-ㅎ, ㅏ-ㅣ)
            (0x3130...0x318F).contains(scalar.value) ||
            // Hangul Compatibility Jamo
            (0x1100...0x11FF).contains(scalar.value)
        }
    }

    /// Check if the string is predominantly Korean
    var isPredominantlyKorean: Bool {
        let koreanCount = unicodeScalars.filter { scalar in
            (0xAC00...0xD7AF).contains(scalar.value) ||
            (0x3130...0x318F).contains(scalar.value) ||
            (0x1100...0x11FF).contains(scalar.value)
        }.count

        let letterCount = unicodeScalars.filter { CharacterSet.letters.contains($0) }.count

        guard letterCount > 0 else { return false }
        return Double(koreanCount) / Double(letterCount) > 0.3
    }

    /// Detect the likely language of the string
    var detectedLanguage: DetectedLanguage {
        if isPredominantlyKorean {
            return .korean
        } else {
            return .english
        }
    }
}

enum DetectedLanguage {
    case korean
    case english
    case unknown

    var displayName: String {
        switch self {
        case .korean: return "Korean"
        case .english: return "English"
        case .unknown: return "Unknown"
        }
    }
}
