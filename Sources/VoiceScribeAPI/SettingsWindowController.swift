import AppKit

final class SettingsWindowController: NSObject, NSWindowDelegate {
    static let shared = SettingsWindowController()

    private var window: NSWindow?
    private var baseURLField: NSTextField?
    private var apiKeyField: NSSecureTextField?
    private var modelField: NSTextField?

    private override init() {}

    func showWindow() {
        if let existing = window {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 240),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        win.title = "VoiceScribeAPI Settings"
        win.delegate = self
        win.center()
        win.isReleasedWhenClosed = false

        let content = NSView(frame: NSRect(x: 0, y: 0, width: 420, height: 240))

        let labelWidth: CGFloat = 110
        let fieldX: CGFloat = 130
        let fieldWidth: CGFloat = 260
        let rowHeight: CGFloat = 28
        let startY: CGFloat = 175

        // API Base URL
        let urlLabel = makeLabel("API Base URL:")
        urlLabel.frame = NSRect(x: 20, y: startY, width: labelWidth, height: rowHeight)
        content.addSubview(urlLabel)

        let urlField = NSTextField(frame: NSRect(x: fieldX, y: startY, width: fieldWidth, height: rowHeight))
        urlField.stringValue = UserDefaults.standard.string(forKey: "apiBaseURL") ?? "https://api.openai.com/v1"
        urlField.placeholderString = "https://api.openai.com/v1"
        content.addSubview(urlField)
        self.baseURLField = urlField

        // API Key
        let keyLabel = makeLabel("API Key:")
        keyLabel.frame = NSRect(x: 20, y: startY - 44, width: labelWidth, height: rowHeight)
        content.addSubview(keyLabel)

        let keyField = NSSecureTextField(frame: NSRect(x: fieldX, y: startY - 44, width: fieldWidth, height: rowHeight))
        keyField.stringValue = UserDefaults.standard.string(forKey: "apiKey") ?? ""
        keyField.placeholderString = "sk-..."
        content.addSubview(keyField)
        self.apiKeyField = keyField

        // Model
        let modelLabel = makeLabel("Model:")
        modelLabel.frame = NSRect(x: 20, y: startY - 88, width: labelWidth, height: rowHeight)
        content.addSubview(modelLabel)

        let modelField = NSTextField(frame: NSRect(x: fieldX, y: startY - 88, width: fieldWidth, height: rowHeight))
        modelField.stringValue = UserDefaults.standard.string(forKey: "apiModel") ?? "whisper-1"
        modelField.placeholderString = "whisper-1"
        content.addSubview(modelField)
        self.modelField = modelField

        // Buttons
        let clearButton = NSButton(frame: NSRect(x: fieldX, y: 20, width: 100, height: 32))
        clearButton.title = "Clear Key"
        clearButton.bezelStyle = .rounded
        clearButton.target = self
        clearButton.action = #selector(clearKey)
        content.addSubview(clearButton)

        let saveButton = NSButton(frame: NSRect(x: fieldX + 160, y: 20, width: 100, height: 32))
        saveButton.title = "Save"
        saveButton.bezelStyle = .rounded
        saveButton.keyEquivalent = "\r"
        saveButton.target = self
        saveButton.action = #selector(save)
        content.addSubview(saveButton)

        win.contentView = content
        self.window = win

        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func makeLabel(_ title: String) -> NSTextField {
        let label = NSTextField(labelWithString: title)
        label.alignment = .right
        label.font = .systemFont(ofSize: 13)
        return label
    }

    @objc private func save() {
        let defaults = UserDefaults.standard
        let baseURL = baseURLField?.stringValue.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let apiKey = apiKeyField?.stringValue.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let model = modelField?.stringValue.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        defaults.set(baseURL.isEmpty ? "https://api.openai.com/v1" : baseURL, forKey: "apiBaseURL")
        defaults.set(apiKey, forKey: "apiKey")
        defaults.set(model.isEmpty ? "whisper-1" : model, forKey: "apiModel")

        window?.close()
    }

    @objc private func clearKey() {
        apiKeyField?.stringValue = ""
        UserDefaults.standard.removeObject(forKey: "apiKey")
    }

    func windowWillClose(_ notification: Notification) {
        window = nil
        baseURLField = nil
        apiKeyField = nil
        modelField = nil
    }
}
