import SwiftUI
import AppKit

// MARK: - Shortcut Recorder View

struct ShortcutRecorderView: NSViewRepresentable {
    @Binding var key: String
    @Binding var modifiers: Set<ShortcutDefinition.ModifierKey>
    @Binding var isRecording: Bool
    var onComplete: (() -> Void)?

    func makeNSView(context: Context) -> ShortcutRecorderNSView {
        let view = ShortcutRecorderNSView()
        view.delegate = context.coordinator
        return view
    }

    func updateNSView(_ nsView: ShortcutRecorderNSView, context: Context) {
        nsView.isRecording = isRecording
        if isRecording {
            nsView.window?.makeFirstResponder(nsView)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, ShortcutRecorderNSViewDelegate {
        var parent: ShortcutRecorderView

        init(_ parent: ShortcutRecorderView) {
            self.parent = parent
        }

        func shortcutRecorded(key: String, modifiers: Set<ShortcutDefinition.ModifierKey>) {
            parent.key = key
            parent.modifiers = modifiers
            parent.isRecording = false
            parent.onComplete?()
        }

        func recordingCancelled() {
            parent.isRecording = false
        }
    }
}

// MARK: - NS View Delegate Protocol

protocol ShortcutRecorderNSViewDelegate: AnyObject {
    func shortcutRecorded(key: String, modifiers: Set<ShortcutDefinition.ModifierKey>)
    func recordingCancelled()
}

// MARK: - NS View Implementation

class ShortcutRecorderNSView: NSView {
    weak var delegate: ShortcutRecorderNSViewDelegate?
    var isRecording: Bool = false {
        didSet {
            needsDisplay = true
        }
    }

    override var acceptsFirstResponder: Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        let backgroundColor: NSColor = isRecording ? .selectedContentBackgroundColor : .controlBackgroundColor
        backgroundColor.setFill()
        NSBezierPath(roundedRect: bounds, xRadius: 4, yRadius: 4).fill()

        let text = isRecording ? "Press shortcut..." : "Click to record"
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 12),
            .foregroundColor: isRecording ? NSColor.white : NSColor.secondaryLabelColor
        ]

        let attributedString = NSAttributedString(string: text, attributes: attributes)
        let textSize = attributedString.size()
        let textRect = NSRect(
            x: (bounds.width - textSize.width) / 2,
            y: (bounds.height - textSize.height) / 2,
            width: textSize.width,
            height: textSize.height
        )
        attributedString.draw(in: textRect)
    }

    override func mouseDown(with event: NSEvent) {
        isRecording = true
        window?.makeFirstResponder(self)
    }

    override func keyDown(with event: NSEvent) {
        guard isRecording else {
            super.keyDown(with: event)
            return
        }

        // Handle escape to cancel
        if event.keyCode == 53 { // Escape key
            delegate?.recordingCancelled()
            return
        }

        // Get modifiers
        var modifiers = Set<ShortcutDefinition.ModifierKey>()
        if event.modifierFlags.contains(.command) {
            modifiers.insert(.command)
        }
        if event.modifierFlags.contains(.shift) {
            modifiers.insert(.shift)
        }
        if event.modifierFlags.contains(.option) {
            modifiers.insert(.option)
        }
        if event.modifierFlags.contains(.control) {
            modifiers.insert(.control)
        }

        // Require at least Command modifier for shortcuts
        guard modifiers.contains(.command) else {
            return
        }

        // Get the key
        let key = keyStringFromEvent(event)

        guard !key.isEmpty else { return }

        delegate?.shortcutRecorded(key: key, modifiers: modifiers)
    }

    private func keyStringFromEvent(_ event: NSEvent) -> String {
        // Special keys by keyCode
        switch event.keyCode {
        case 36: return "return"
        case 48: return "tab"
        case 49: return "space"
        case 51: return "delete"
        case 53: return "escape"
        case 123: return "left"
        case 124: return "right"
        case 125: return "down"
        case 126: return "up"
        default:
            break
        }

        // Regular character keys
        if let characters = event.charactersIgnoringModifiers?.lowercased(),
           !characters.isEmpty {
            // Filter out non-printable characters
            let char = characters.first!
            if char.isLetter || char.isNumber || "[]\\;',./`-=".contains(char) {
                return String(char)
            }
        }

        return ""
    }

    override func resignFirstResponder() -> Bool {
        if isRecording {
            delegate?.recordingCancelled()
        }
        return super.resignFirstResponder()
    }
}

// MARK: - Shortcut Recorder Button (SwiftUI Wrapper)

struct ShortcutRecorderButton: View {
    let action: ShortcutAction
    @ObservedObject var manager: KeyboardShortcutManager
    @State private var isRecording = false
    @State private var tempKey: String = ""
    @State private var tempModifiers: Set<ShortcutDefinition.ModifierKey> = []

    var body: some View {
        HStack {
            Text(action.displayName)
                .foregroundColor(.primary)

            Spacer()

            if isRecording {
                ShortcutRecorderView(
                    key: $tempKey,
                    modifiers: $tempModifiers,
                    isRecording: $isRecording,
                    onComplete: {
                        if !tempKey.isEmpty {
                            manager.updateShortcut(for: action, key: tempKey, modifiers: tempModifiers)
                        }
                    }
                )
                .frame(width: 120, height: 24)
            } else {
                Button(action: {
                    let current = manager.getShortcut(for: action)
                    tempKey = current.key
                    tempModifiers = current.modifiers
                    isRecording = true
                }) {
                    Text(manager.getShortcut(for: action).displayString)
                        .font(.system(.body, design: .monospaced))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(4)
                }
                .buttonStyle(.plain)
            }

            Button(action: {
                manager.resetShortcut(for: action)
            }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.borderless)
            .help("Reset to default")
        }
        .padding(.vertical, 4)
    }
}
