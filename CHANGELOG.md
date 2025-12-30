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

### Files Created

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

### Dependencies
- SwiftTerm 1.2.0+ (SPM)

### Build Configuration
- Deployment Target: macOS 13.0
- Swift Version: 5.9
- Xcode Version: 15.0+

---

[Unreleased]: https://github.com/yourusername/terminal-for-english/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/yourusername/terminal-for-english/releases/tag/v1.0.0
