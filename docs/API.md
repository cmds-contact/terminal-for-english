# API Reference

## DeepL Service

### Overview

DeepL API와 통신하는 비동기 서비스입니다. Swift Concurrency (async/await)를 사용합니다.

### Initialization

```swift
let service = DeepLService(apiKey: "your-api-key")
```

**API Key Format:**
- Free API: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx:fx`
- Pro API: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`

Free API 키는 자동으로 `api-free.deepl.com` 엔드포인트를 사용합니다.

### Methods

#### translate

텍스트를 번역합니다.

```swift
func translate(
    text: String,
    sourceLang: LanguageCode? = nil,
    targetLang: LanguageCode
) async throws -> TranslationResult
```

**Parameters:**
| Name | Type | Required | Description |
|------|------|----------|-------------|
| text | String | Yes | 번역할 텍스트 |
| sourceLang | LanguageCode? | No | 소스 언어 (nil = 자동 감지) |
| targetLang | LanguageCode | Yes | 대상 언어 |

**Returns:**
```swift
struct TranslationResult {
    let translatedText: String
    let detectedSourceLang: LanguageCode?
}
```

**Example:**
```swift
let service = DeepLService(apiKey: apiKey)
let result = try await service.translate(
    text: "안녕하세요",
    targetLang: .englishUS
)
print(result.translatedText) // "Hello"
```

**Errors:**
| Error | HTTP Code | Description |
|-------|-----------|-------------|
| invalidAPIKey | 401, 403 | API 키가 유효하지 않음 |
| rateLimitExceeded | 429 | 요청 속도 제한 초과 |
| quotaExceeded | 456 | 월간 문자 수 할당량 초과 |
| networkError | - | 네트워크 연결 오류 |
| invalidResponse | - | 응답 파싱 실패 |

#### getUsage

현재 API 사용량을 조회합니다.

```swift
func getUsage() async throws -> (characterCount: Int, characterLimit: Int)
```

**Returns:**
- `characterCount`: 이번 달 사용한 문자 수
- `characterLimit`: 월간 문자 수 제한

**Example:**
```swift
let (used, limit) = try await service.getUsage()
print("Used: \(used) / \(limit)")
```

### Language Codes

```swift
enum LanguageCode: String {
    case korean = "KO"
    case englishUS = "EN-US"
    case englishGB = "EN-GB"
    case english = "EN"  // Generic English
}
```

---

## Keychain Service

### Overview

macOS Keychain에 민감한 데이터를 안전하게 저장합니다.

### Usage

```swift
// Singleton 인스턴스
let keychain = KeychainService.shared

// API 키 저장
keychain.saveAPIKey("your-api-key")

// API 키 조회
if let key = keychain.getAPIKey() {
    print("API Key: \(key)")
}

// API 키 삭제
keychain.deleteAPIKey()
```

### Methods

#### saveAPIKey

API 키를 Keychain에 저장합니다.

```swift
func saveAPIKey(_ key: String)
```

기존 키가 있으면 덮어씁니다.

#### getAPIKey

저장된 API 키를 조회합니다.

```swift
func getAPIKey() -> String?
```

키가 없으면 `nil`을 반환합니다.

#### deleteAPIKey

저장된 API 키를 삭제합니다.

```swift
func deleteAPIKey()
```

---

## Translation Entry Model

### Structure

```swift
struct TranslationEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let sourceText: String
    let translatedText: String
    let sourceLanguage: String
    let targetLanguage: String
    let timestamp: Date
}
```

### Usage

```swift
let entry = TranslationEntry(
    sourceText: "안녕하세요",
    translatedText: "Hello",
    sourceLanguage: "KO",
    targetLanguage: "EN-US"
)
```

---

## Translation Direction

### Enum

```swift
enum TranslationDirection: String, CaseIterable {
    case koreanToEnglish = "ko_en"
    case englishToKorean = "en_ko"
}
```

### Properties

| Property | Type | Description |
|----------|------|-------------|
| displayName | String | UI 표시용 이름 (예: "KO → EN") |
| sourceLang | LanguageCode | 소스 언어 코드 |
| targetLang | LanguageCode | 대상 언어 코드 |

### Methods

```swift
mutating func toggle()  // 방향 전환
```

---

## String Extensions

### containsKorean

문자열에 한글이 포함되어 있는지 확인합니다.

```swift
"안녕".containsKorean  // true
"Hello".containsKorean  // false
"Hello 안녕".containsKorean  // true
```

### isPredominantlyKorean

문자열이 주로 한글로 구성되어 있는지 확인합니다.

```swift
"안녕하세요 Hello".isPredominantlyKorean  // true (한글 비율 > 30%)
"Hello World 안녕".isPredominantlyKorean  // false
```

### detectedLanguage

문자열의 언어를 감지합니다.

```swift
"안녕하세요".detectedLanguage  // .korean
"Hello".detectedLanguage  // .english
```

**반환 타입:**
```swift
enum DetectedLanguage {
    case korean
    case english
    case unknown
}
```
