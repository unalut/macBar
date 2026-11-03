import AppKit

enum Alerts {
    /// Simple informational / error alert.
    static func info(title: String, message: String = "", style: NSAlert.Style = .informational) {
        NSApp.activate(ignoringOtherApps: true)
        let a = NSAlert()
        a.alertStyle = style
        a.messageText = title
        a.informativeText = message
        a.addButton(withTitle: L(.commonOK))
        a.runModal()
    }

    /// Returns the index of the clicked button (0 = first button).
    @discardableResult
    static func choose(title: String, message: String, buttons: [String], style: NSAlert.Style = .warning) -> Int {
        NSApp.activate(ignoringOtherApps: true)
        let a = NSAlert()
        a.alertStyle = style
        a.messageText = title
        a.informativeText = message
        buttons.forEach { a.addButton(withTitle: $0) }
        let response = a.runModal()
        return response.rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
    }
}
