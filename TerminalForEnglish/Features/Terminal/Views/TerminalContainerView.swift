import SwiftUI
import SwiftTerm

struct TerminalContainerView: NSViewRepresentable {
    @Binding var terminalView: LocalProcessTerminalView?
    var onOutputReceived: ((String) -> Void)?

    func makeNSView(context: Context) -> NSView {
        let containerView = NSView()
        containerView.wantsLayer = true

        let terminal = LocalProcessTerminalView(frame: .zero)
        terminal.translatesAutoresizingMaskIntoConstraints = false
        terminal.processDelegate = context.coordinator

        // Configure terminal appearance
        terminal.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)

        containerView.addSubview(terminal)

        NSLayoutConstraint.activate([
            terminal.topAnchor.constraint(equalTo: containerView.topAnchor),
            terminal.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            terminal.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            terminal.trailingAnchor.constraint(equalTo: containerView.trailingAnchor)
        ])

        // Start the shell process
        let shell = ProcessInfo.processInfo.environment["SHELL"] ?? "/bin/zsh"
        terminal.startProcess(executable: shell, execName: "Terminal")

        DispatchQueue.main.async {
            self.terminalView = terminal
        }

        return containerView
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        // Update terminal if needed
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onOutputReceived: onOutputReceived)
    }

    class Coordinator: NSObject, LocalProcessTerminalViewDelegate {
        var onOutputReceived: ((String) -> Void)?

        init(onOutputReceived: ((String) -> Void)?) {
            self.onOutputReceived = onOutputReceived
        }

        func hostCurrentDirectoryUpdate(source: TerminalView, directory: String?) {
            // Handle directory change
        }

        func sizeChanged(source: LocalProcessTerminalView, newCols: Int, newRows: Int) {
            // Handle size change
        }

        func setTerminalTitle(source: LocalProcessTerminalView, title: String) {
            // Handle title change
        }

        func processTerminated(source: TerminalView, exitCode: Int32?) {
            // Handle process termination
            print("Terminal process terminated with code: \(exitCode ?? -1)")
        }
    }
}

// MARK: - Terminal Extension for sending text
extension LocalProcessTerminalView {
    func sendText(_ text: String) {
        let bytes = Array(text.utf8)
        send(bytes)
    }

    func sendCommand(_ command: String) {
        sendText(command + "\n")
    }
}
