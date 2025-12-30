import SwiftUI

// MARK: - Shortcut Action Enum

enum ShortcutAction: String, CaseIterable, Codable, Identifiable {
    case toggleSidebar
    case translateAndSend
    case copyTranslation
    case switchDirection
    case clearFields
    case focusTerminal
    case focusTranslation

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .toggleSidebar: return "Toggle Sidebar"
        case .translateAndSend: return "Translate & Send"
        case .copyTranslation: return "Copy Translation"
        case .switchDirection: return "Switch Direction"
        case .clearFields: return "Clear Fields"
        case .focusTerminal: return "Focus Terminal"
        case .focusTranslation: return "Focus Translation"
        }
    }
}

// MARK: - Shortcut Definition

struct ShortcutDefinition: Codable, Equatable {
    let action: ShortcutAction
    var key: String           // "t", "return", "1", etc.
    var modifiers: Set<ModifierKey>

    enum ModifierKey: String, Codable, CaseIterable {
        case command
        case shift
        case option
        case control

        var eventModifier: EventModifiers {
            switch self {
            case .command: return .command
            case .shift: return .shift
            case .option: return .option
            case .control: return .control
            }
        }

        var symbol: String {
            switch self {
            case .command: return "⌘"
            case .shift: return "⇧"
            case .option: return "⌥"
            case .control: return "⌃"
            }
        }
    }

    var displayString: String {
        let modifierSymbols = modifiers.sorted { $0.rawValue < $1.rawValue }
            .map { $0.symbol }
            .joined()

        let keySymbol: String
        switch key.lowercased() {
        case "return": keySymbol = "↩"
        case "delete": keySymbol = "⌫"
        case "escape": keySymbol = "⎋"
        case "tab": keySymbol = "⇥"
        case "space": keySymbol = "␣"
        case "up": keySymbol = "↑"
        case "down": keySymbol = "↓"
        case "left": keySymbol = "←"
        case "right": keySymbol = "→"
        default: keySymbol = key.uppercased()
        }

        return modifierSymbols + keySymbol
    }

    var keyEquivalent: KeyEquivalent {
        switch key.lowercased() {
        case "return": return .return
        case "delete": return .delete
        case "escape": return .escape
        case "tab": return .tab
        case "space": return .space
        case "up": return .upArrow
        case "down": return .downArrow
        case "left": return .leftArrow
        case "right": return .rightArrow
        default:
            if let char = key.first {
                return KeyEquivalent(char)
            }
            return KeyEquivalent("a") // Fallback
        }
    }

    var eventModifiers: EventModifiers {
        var result: EventModifiers = []
        for modifier in modifiers {
            result.insert(modifier.eventModifier)
        }
        return result
    }
}

// MARK: - Keyboard Shortcut Manager

@MainActor
class KeyboardShortcutManager: ObservableObject {
    static let shared = KeyboardShortcutManager()

    private let storageKey = "customKeyboardShortcuts"
    private let reservedShortcuts: Set<String> = ["⌘Q", "⌘W", "⌘H", "⌘M", "⌘,"]

    @Published var shortcuts: [ShortcutAction: ShortcutDefinition] = [:]
    @Published var shortcutsVersion: Int = 0 // Used to force view refresh

    private init() {
        load()
    }

    // MARK: - Default Shortcuts

    static let defaults: [ShortcutAction: ShortcutDefinition] = [
        .toggleSidebar: ShortcutDefinition(action: .toggleSidebar, key: "t", modifiers: [.command, .shift]),
        .translateAndSend: ShortcutDefinition(action: .translateAndSend, key: "return", modifiers: [.command]),
        .copyTranslation: ShortcutDefinition(action: .copyTranslation, key: "c", modifiers: [.command, .shift]),
        .switchDirection: ShortcutDefinition(action: .switchDirection, key: "d", modifiers: [.command]),
        .clearFields: ShortcutDefinition(action: .clearFields, key: "k", modifiers: [.command]),
        .focusTerminal: ShortcutDefinition(action: .focusTerminal, key: "1", modifiers: [.command]),
        .focusTranslation: ShortcutDefinition(action: .focusTranslation, key: "2", modifiers: [.command])
    ]

    // MARK: - Public Methods

    func getShortcut(for action: ShortcutAction) -> ShortcutDefinition {
        shortcuts[action] ?? Self.defaults[action]!
    }

    func updateShortcut(for action: ShortcutAction, key: String, modifiers: Set<ShortcutDefinition.ModifierKey>) {
        let newShortcut = ShortcutDefinition(action: action, key: key, modifiers: modifiers)

        // Check for reserved shortcuts
        if reservedShortcuts.contains(newShortcut.displayString) {
            return
        }

        // Check for duplicates
        for (existingAction, existingShortcut) in shortcuts {
            if existingAction != action &&
               existingShortcut.key == key &&
               existingShortcut.modifiers == modifiers {
                // Remove duplicate from existing action
                shortcuts[existingAction] = Self.defaults[existingAction]
            }
        }

        shortcuts[action] = newShortcut
        shortcutsVersion += 1
        save()
    }

    func resetToDefaults() {
        shortcuts = Self.defaults
        shortcutsVersion += 1
        save()
    }

    func resetShortcut(for action: ShortcutAction) {
        shortcuts[action] = Self.defaults[action]
        shortcutsVersion += 1
        save()
    }

    // MARK: - Persistence

    private func save() {
        let shortcutsArray = Array(shortcuts.values)
        if let encoded = try? JSONEncoder().encode(shortcutsArray) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([ShortcutDefinition].self, from: data) else {
            shortcuts = Self.defaults
            return
        }

        shortcuts = Dictionary(uniqueKeysWithValues: decoded.map { ($0.action, $0) })

        // Fill in any missing shortcuts with defaults
        for action in ShortcutAction.allCases {
            if shortcuts[action] == nil {
                shortcuts[action] = Self.defaults[action]
            }
        }
    }

    // MARK: - Validation

    func isReserved(_ displayString: String) -> Bool {
        reservedShortcuts.contains(displayString)
    }

    func isDuplicate(key: String, modifiers: Set<ShortcutDefinition.ModifierKey>, excluding action: ShortcutAction) -> ShortcutAction? {
        for (existingAction, existingShortcut) in shortcuts {
            if existingAction != action &&
               existingShortcut.key == key &&
               existingShortcut.modifiers == modifiers {
                return existingAction
            }
        }
        return nil
    }
}
