# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Planned
- Multiple terminal tabs
- Translation caching
- Clipboard auto-translation
- Custom terminology/glossary
- Offline translation model support

---

## [1.1.0] - 2024-12-30

### Added

#### Keyboard Shortcut Customization
- **ShortcutRecorderView**: macOS 시스템 환경설정 스타일의 키 입력 캡처 UI
- **KeyboardShortcutManager**: 7개 단축키 중앙 관리 및 UserDefaults 저장
- Settings → Shortcuts 탭에서 모든 단축키 커스터마이징 가능
- 개별 단축키 리셋 및 전체 기본값 복원 기능
- 시스템 단축키(⌘Q, ⌘W 등) 충돌 방지

#### Focus Management
- ⌘1 (Focus Terminal) 단축키 구현 - 이제 실제로 작동
- ⌘2 (Focus Translation) 단축키 구현 - 이제 실제로 작동
- NSEvent 글로벌 모니터링을 통한 포커스 전환

### Changed
- 모든 단축키가 하드코딩에서 동적 바인딩으로 변경
- ShortcutsSettingsView: 읽기 전용 → 편집 가능한 UI
- TranslationSidebarView: focusedElement 바인딩 추가

### Technical
- `KeyboardShortcutManager.swift` 생성 (Core/Services/)
- `ShortcutRecorderView.swift` 생성 (Features/Settings/Views/)
- `ShortcutDefinition` 모델: Codable, key + modifiers 저장
- `ShortcutAction` enum: 7개 액션 정의
- View.id() modifier를 통한 단축키 변경 시 뷰 갱신

### Files Created
```
Core/Services/KeyboardShortcutManager.swift
Features/Settings/Views/ShortcutRecorderView.swift
```

### Files Modified
```
App/TerminalForEnglishApp.swift
Features/MainWindow/Views/MainWindowView.swift
Features/Translation/Views/TranslationSidebarView.swift
Features/Settings/Views/SettingsView.swift
```

---

## [1.0.0] - 2024-12-30

### Fixed
- SwiftTerm API compatibility issues
  - Fixed `LocalProcessTerminalViewDelegate` protocol conformance (correct parameter types)
  - Fixed `send()` method to use `[UInt8]` instead of `Data`
  - Removed incompatible `installColors()` call
- macOS 13.0 compatibility
  - Fixed `onChange` API to use legacy signature for macOS 13 support

### Added

#### Core Features
- **Terminal Emulation**: Full terminal emulation using SwiftTerm library
  - Native shell process spawning (zsh, bash)
  - Complete PTY support
  - ANSI color support

- **Translation Service**: DeepL API integration
  - Korean → English translation
  - English → Korean translation
  - Auto language detection
  - Rate limiting and error handling
  - Support for both Free and Pro API tiers

- **Translation UI**: Collapsible sidebar
  - Real-time translation with 300ms debounce
  - Direction toggle (KO↔EN)
  - Translation history (last 50 entries)
  - Copy to clipboard
  - Send to terminal

- **Settings**
  - DeepL API key management (Keychain storage)
  - API usage monitoring
  - Terminal font size configuration
  - Shell selection (zsh/bash/fish)

- **Keyboard Shortcuts**
  - `Cmd+Shift+T`: Toggle sidebar
  - `Cmd+Return`: Translate and send
  - `Cmd+Shift+C`: Copy translation
  - `Cmd+D`: Switch direction
  - `Cmd+1`: Focus terminal
  - `Cmd+2`: Focus translation input
  - `Cmd+K`: Clear fields

#### Technical
- SwiftUI-based UI with MVVM architecture
- NSViewRepresentable wrapper for SwiftTerm
- Secure API key storage using Keychain
- Async/await based networking
- xcodegen project generation

### Security
- API keys stored in macOS Keychain
- No hardcoded credentials
- Network client permission only (no sandbox for terminal access)

---

## Development Log

### 2024-12-30 - Initial Development

#### Phase 1: Project Setup (Completed)
- [x] Created Xcode project structure
- [x] Configured xcodegen with `project.yml`
- [x] Added SwiftTerm as SPM dependency
- [x] Set up entitlements for terminal and network access

#### Phase 2: Core Services (Completed)
- [x] Implemented `DeepLService` - async API client
  - POST /v2/translate
  - GET /v2/usage
  - Error handling (rate limit, quota, auth)
- [x] Implemented `KeychainService` - secure storage
- [x] Created `TranslationEntry` model
- [x] Added Korean language detection extension

#### Phase 3: UI Implementation (Completed)
- [x] Created `TerminalContainerView` - SwiftTerm NSViewRepresentable
- [x] Created `MainWindowView` - HSplitView layout
- [x] Created `TranslationSidebarView` - translation panel
- [x] Created `TranslationViewModel` - state management
- [x] Created `SettingsView` - preferences window

#### Phase 4: Integration (Completed)
- [x] Connected translation output to terminal input
- [x] Implemented bidirectional translation flow
- [x] Added translation history persistence
- [x] Implemented onboarding flow for API key

#### Phase 5: Polish (Completed)
- [x] Added keyboard shortcuts
- [x] Implemented error toasts
- [x] Added loading indicators
- [x] Created app icon placeholder

### Files Created (v1.0.0)

```
TerminalForEnglish/
├── App/
│   └── TerminalForEnglishApp.swift
├── Features/
│   ├── Terminal/Views/TerminalContainerView.swift
│   ├── Translation/
│   │   ├── Services/DeepLService.swift
│   │   ├── ViewModels/TranslationViewModel.swift
│   │   └── Views/TranslationSidebarView.swift
│   ├── MainWindow/Views/MainWindowView.swift
│   └── Settings/Views/SettingsView.swift
├── Core/
│   ├── Models/TranslationEntry.swift
│   ├── Services/KeychainService.swift
│   └── Extensions/String+Language.swift
└── Resources/
    ├── Info.plist
    ├── TerminalForEnglish.entitlements
    └── Assets.xcassets/
```

### Files Added (v1.1.0)

```
TerminalForEnglish/
├── Core/
│   └── Services/
│       └── KeyboardShortcutManager.swift   # NEW
└── Features/
    └── Settings/Views/
        └── ShortcutRecorderView.swift      # NEW
```

### Dependencies
- SwiftTerm 1.2.0+ (SPM)

### Build Configuration
- Deployment Target: macOS 13.0
- Swift Version: 5.9
- Xcode Version: 15.0+

---

[Unreleased]: https://github.com/yourusername/terminal-for-english/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/yourusername/terminal-for-english/releases/tag/v1.0.0
