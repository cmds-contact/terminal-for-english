# Development Guide

## Architecture Overview

### MVVM Pattern

```
┌─────────────────────────────────────────────────────────────────┐
│                         View Layer                               │
│  ┌───────────────┐  ┌──────────────────┐  ┌─────────────────┐  │
│  │ MainWindowView│  │TranslationSidebar│  │TerminalContainer│  │
│  └───────┬───────┘  └────────┬─────────┘  └────────┬────────┘  │
│          │                   │                     │            │
└──────────┼───────────────────┼─────────────────────┼────────────┘
           │                   │                     │
           ▼                   ▼                     ▼
┌──────────────────────────────────────────────────────────────────┐
│                      ViewModel Layer                              │
│  ┌─────────────┐  ┌──────────────────────┐                       │
│  │  AppState   │  │ TranslationViewModel │                       │
│  │ (Global)    │  │ (Translation State)  │                       │
│  └──────┬──────┘  └──────────┬───────────┘                       │
│         │                    │                                    │
└─────────┼────────────────────┼────────────────────────────────────┘
          │                    │
          ▼                    ▼
┌──────────────────────────────────────────────────────────────────┐
│                       Service Layer                               │
│  ┌────────────────┐  ┌─────────────┐  ┌──────────────────┐       │
│  │ KeychainService│  │ DeepLService│  │ SwiftTerm (PTY)  │       │
│  └────────────────┘  └─────────────┘  └──────────────────┘       │
└──────────────────────────────────────────────────────────────────┘
```

### Data Flow

```
Korean Input → TranslationViewModel → DeepLService → API
                     │
                     ▼
              TranslationResult
                     │
                     ▼
           TranslationSidebarView
                     │
                     ▼ (Send to Terminal)
           TerminalContainerView → SwiftTerm → Shell
```

## Key Components

### 1. TerminalContainerView

SwiftTerm의 `LocalProcessTerminalView`를 SwiftUI에 통합하는 NSViewRepresentable 래퍼.

```swift
struct TerminalContainerView: NSViewRepresentable {
    @Binding var terminalView: LocalProcessTerminalView?

    func makeNSView(context: Context) -> NSView {
        // SwiftTerm 뷰 생성 및 셸 프로세스 시작
    }

    class Coordinator: LocalProcessTerminalViewDelegate {
        // 터미널 이벤트 처리 (출력, 크기 변경, 종료)
    }
}
```

**주요 기능:**
- 셸 프로세스 생성 및 관리
- 터미널 출력 캡처
- 명령어 전송 (`sendCommand()`)

### 2. DeepLService

DeepL API와의 통신을 담당하는 actor 기반 서비스.

```swift
actor DeepLService {
    func translate(text: String, sourceLang: LanguageCode?, targetLang: LanguageCode)
        async throws -> TranslationResult

    func getUsage() async throws -> (characterCount: Int, characterLimit: Int)
}
```

**API 엔드포인트:**
- `POST /v2/translate` - 번역 요청
- `GET /v2/usage` - 사용량 조회

**에러 처리:**
- 401/403: Invalid API key
- 429: Rate limit exceeded
- 456: Quota exceeded

### 3. TranslationViewModel

번역 상태 관리 및 비즈니스 로직.

```swift
@MainActor
class TranslationViewModel: ObservableObject {
    @Published var inputText: String
    @Published var outputText: String
    @Published var direction: TranslationDirection
    @Published var isTranslating: Bool
    @Published var history: [TranslationEntry]

    func translate()           // 디바운스 적용 번역
    func translateImmediately() // 즉시 번역
    func toggleDirection()     // 방향 전환
}
```

**디바운싱:** 입력 변경 시 300ms 대기 후 번역 요청.

### 4. KeychainService

macOS Keychain을 사용한 API 키 보안 저장.

```swift
final class KeychainService {
    func saveAPIKey(_ key: String)
    func getAPIKey() -> String?
    func deleteAPIKey()
}
```

## Building & Running

### Prerequisites

```bash
# Xcode Command Line Tools
xcode-select --install

# xcodegen (프로젝트 생성용)
brew install xcodegen
```

### Build Commands

```bash
# 프로젝트 생성
xcodegen generate

# Debug 빌드
xcodebuild -project TerminalForEnglish.xcodeproj \
           -scheme TerminalForEnglish \
           -configuration Debug \
           build

# Release 빌드
xcodebuild -project TerminalForEnglish.xcodeproj \
           -scheme TerminalForEnglish \
           -configuration Release \
           build

# 클린 빌드
xcodebuild clean build -project TerminalForEnglish.xcodeproj \
                       -scheme TerminalForEnglish
```

### Running Tests

```bash
xcodebuild test -project TerminalForEnglish.xcodeproj \
                -scheme TerminalForEnglish \
                -destination 'platform=macOS'
```

## Adding New Features

### 새로운 번역 서비스 추가

1. `Features/Translation/Services/`에 새 서비스 파일 생성
2. `TranslationServiceProtocol` 구현 (향후 추상화 시)
3. `TranslationViewModel`에서 서비스 교체 로직 추가

### 새로운 키보드 단축키 추가

1. `TerminalForEnglishApp.swift`의 `.commands` 수정:

```swift
.commands {
    CommandGroup(after: .sidebar) {
        Button("New Action") {
            // action
        }
        .keyboardShortcut("n", modifiers: [.command, .shift])
    }
}
```

### 새로운 설정 항목 추가

1. `@AppStorage` 프로퍼티 추가
2. `SettingsView.swift`에 UI 추가

```swift
@AppStorage("newSetting") private var newSetting: Bool = false

Toggle("New Setting", isOn: $newSetting)
```

## Debugging

### 콘솔 로그

```swift
#if DEBUG
print("[DEBUG] Translation result: \(result)")
#endif
```

### 네트워크 디버깅

Xcode의 Network Inspector 또는 Charles Proxy 사용.

### SwiftTerm 디버깅

`LocalProcessTerminalViewDelegate` 메서드에 로그 추가:

```swift
func dataReceived(terminal: Terminal, slice: ArraySlice<UInt8>) {
    let text = String(bytes: slice, encoding: .utf8) ?? ""
    print("[Terminal Output] \(text)")
}
```

## Code Style

- SwiftLint 규칙 준수 (향후 추가 예정)
- MARK 주석으로 섹션 구분
- 공개 API에 문서화 주석 추가

```swift
/// 텍스트를 번역합니다.
/// - Parameters:
///   - text: 번역할 텍스트
///   - targetLang: 대상 언어
/// - Returns: 번역 결과
func translate(text: String, targetLang: LanguageCode) async throws -> TranslationResult
```

## Troubleshooting

### SwiftTerm 패키지 해결 실패

```bash
# SPM 캐시 클리어
rm -rf ~/Library/Caches/org.swift.swiftpm
rm -rf .build

# Xcode 재시작 후 다시 시도
```

### Keychain 접근 오류

- Signing & Capabilities에서 Keychain Sharing 확인
- 앱 샌드박스 설정 확인 (현재 비활성화)

### 터미널 프로세스 시작 실패

- 엔타이틀먼트 파일 확인
- 셸 경로 확인 (`/bin/zsh`, `/bin/bash`)
