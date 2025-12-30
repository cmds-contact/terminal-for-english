# Terminal for English

> Claude Code 사용을 위한 한영 번역 지원 macOS 터미널 앱

[![macOS](https://img.shields.io/badge/macOS-13.0+-blue.svg)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## Overview

영어 프롬프트 작성이 필요한 Claude Code 사용자를 위한 번역 통합 터미널입니다.
한국어로 명령을 작성하면 영어로 번역하여 터미널에 전송하고, 영어 출력을 한국어로 번역하여 이해를 돕습니다.

## Features

- **네이티브 터미널**: SwiftTerm 기반의 완전한 터미널 에뮬레이션
- **양방향 번역**: 한국어 → 영어 / 영어 → 한국어
- **DeepL API 연동**: 고품질 번역 서비스
- **접이식 사이드바**: 필요할 때만 번역 패널 표시
- **번역 히스토리**: 이전 번역 기록 저장 및 재사용
- **키보드 단축키**: 빠른 워크플로우를 위한 단축키 지원
- **단축키 커스터마이징**: 모든 단축키를 사용자 정의 가능 (v1.1.0+)

## Screenshots

```
┌─────────────────────────────────────────────────────────────────────┐
│ Terminal for English                                                 │
├─────────────────────────────────────────┬───────────────────────────┤
│                                         │  Translation Sidebar      │
│   Terminal View                         │  ─────────────────────    │
│   (SwiftTerm)                           │  Direction: [KO→EN ▾]     │
│                                         │                           │
│   user@mac ~ % claude                   │  Korean Input:            │
│   ╭─────────────────────────────────╮   │  ┌─────────────────────┐  │
│   │  Claude Code                    │   │  │ 파일 목록 보여줘   │  │
│   │  /help for commands             │   │  └─────────────────────┘  │
│   ╰─────────────────────────────────╯   │  [Translate] [Clear]      │
│                                         │                           │
│   > _                                   │  English Output:          │
│                                         │  ┌─────────────────────┐  │
│                                         │  │ Show me the file    │  │
│                                         │  │ list                │  │
│                                         │  └─────────────────────┘  │
│                                         │  [Send to Terminal]       │
└─────────────────────────────────────────┴───────────────────────────┘
```

## Requirements

- macOS 13.0 (Ventura) 이상
- Xcode 15.0 이상
- DeepL API Key ([무료 가입](https://www.deepl.com/pro-api))

## Installation

### From Source

```bash
# 1. 저장소 클론
git clone https://github.com/yourusername/terminal-for-english.git
cd terminal-for-english

# 2. Xcode 프로젝트 생성 (xcodegen 필요)
brew install xcodegen
xcodegen generate

# 3. Xcode에서 열기
open TerminalForEnglish.xcodeproj

# 4. 빌드 및 실행 (Cmd + R)
```

### Dependencies

- [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm) - 터미널 에뮬레이션 라이브러리

## Usage

### 첫 실행

1. 앱 실행 시 DeepL API 키 입력 화면이 표시됩니다
2. [DeepL Pro API](https://www.deepl.com/pro-api)에서 무료 API 키 발급
3. API 키 입력 후 "Save & Continue" 클릭

### 기본 사용법

1. **한국어 → 영어 번역**
   - 사이드바의 Korean Input에 한국어 텍스트 입력
   - 자동으로 번역되거나 "Translate" 버튼 클릭
   - "Send to Terminal" 버튼으로 터미널에 전송

2. **영어 → 한국어 번역**
   - 방향 토글 버튼 클릭 (또는 `Cmd+D`)
   - 영어 텍스트 입력하여 한국어로 번역

### Keyboard Shortcuts

| Action | Default Shortcut |
|--------|------------------|
| Toggle Sidebar | `Cmd + Shift + T` |
| Translate & Send | `Cmd + Return` |
| Copy Translation | `Cmd + Shift + C` |
| Switch Direction | `Cmd + D` |
| Focus Terminal | `Cmd + 1` |
| Focus Translation | `Cmd + 2` |
| Clear Fields | `Cmd + K` |

> **Tip**: Settings → Shortcuts에서 모든 단축키를 커스터마이징할 수 있습니다.
> 단축키 옆 버튼을 클릭하고 원하는 키 조합을 입력하세요.

## Project Structure

```
TerminalForEnglish/
├── App/
│   └── TerminalForEnglishApp.swift       # App entry point
├── Features/
│   ├── Terminal/
│   │   └── Views/
│   │       └── TerminalContainerView.swift
│   ├── Translation/
│   │   ├── Services/
│   │   │   └── DeepLService.swift        # DeepL API client
│   │   ├── ViewModels/
│   │   │   └── TranslationViewModel.swift
│   │   └── Views/
│   │       └── TranslationSidebarView.swift
│   ├── MainWindow/
│   │   └── Views/
│   │       └── MainWindowView.swift
│   └── Settings/
│       └── Views/
│           ├── SettingsView.swift
│           └── ShortcutRecorderView.swift  # Shortcut customization UI
├── Core/
│   ├── Models/
│   │   └── TranslationEntry.swift
│   ├── Services/
│   │   ├── KeychainService.swift         # Secure API key storage
│   │   └── KeyboardShortcutManager.swift # Shortcut management
│   └── Extensions/
│       └── String+Language.swift         # Korean detection
└── Resources/
    ├── Assets.xcassets/
    ├── Info.plist
    └── TerminalForEnglish.entitlements
```

## Tech Stack

| Component | Technology |
|-----------|------------|
| UI Framework | SwiftUI |
| Terminal | SwiftTerm |
| Translation | DeepL API |
| Architecture | MVVM |
| Secure Storage | Keychain |
| Min. Target | macOS 13.0 |

## Configuration

### DeepL API

앱은 DeepL API Free와 Pro 버전 모두 지원합니다:
- Free API: `api-free.deepl.com` (월 500,000자)
- Pro API: `api.deepl.com`

API 키가 `:fx`로 끝나면 자동으로 Free API 엔드포인트를 사용합니다.

### Terminal Settings

Settings > Terminal에서 설정 가능:
- Font size (10-20pt)
- Default shell (zsh, bash, fish)

## Development

### Building

```bash
# Debug build
xcodebuild -project TerminalForEnglish.xcodeproj \
           -scheme TerminalForEnglish \
           -configuration Debug \
           build

# Release build
xcodebuild -project TerminalForEnglish.xcodeproj \
           -scheme TerminalForEnglish \
           -configuration Release \
           archive
```

### Regenerating Project

프로젝트 설정을 변경한 후:

```bash
xcodegen generate
```

## Roadmap

- [ ] 다중 탭 지원
- [ ] 번역 캐싱 (자주 사용하는 문구)
- [ ] 클립보드 자동 번역
- [ ] 사용자 정의 용어집
- [ ] 오프라인 번역 모델 지원

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

MIT License - see [LICENSE](LICENSE) for details.

## Acknowledgments

- [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm) by Miguel de Icaza
- [DeepL](https://www.deepl.com/) for translation API
