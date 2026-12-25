import AppKit

/// "Are you sure?" for the things that cannot be taken back. The safe choice
/// is the default button, so a stray Return keeps what was running.
@MainActor
enum ConfirmationAlert {
    struct Answer {
        var confirmed: Bool
        /// The user ticked "Don't ask again".
        var suppress: Bool
    }

    /// A question with more than one way on. Keeping things as they are is
    /// still the default button.
    /// - Returns: the index of the chosen option, or `nil` to keep going.
    static func choose(title: String, message: String, keep: String, options: [String]) -> Int? {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = title
        alert.informativeText = message
        alert.addButton(withTitle: keep).keyEquivalent = "\r"
        for option in options {
            alert.addButton(withTitle: option).keyEquivalent = ""
        }

        NSApp.activate(ignoringOtherApps: true)

        let index = alert.runModal().rawValue - NSApplication.ModalResponse.alertSecondButtonReturn.rawValue
        return options.indices.contains(index) ? index : nil
    }

    static func ask(
        title: String,
        message: String,
        confirm: String,
        keep: String,
        suppressible: Bool = false
    ) -> Answer {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = title
        alert.informativeText = message

        let keepButton = alert.addButton(withTitle: keep)
        keepButton.keyEquivalent = "\r"
        let confirmButton = alert.addButton(withTitle: confirm)
        confirmButton.hasDestructiveAction = true
        confirmButton.keyEquivalent = ""

        alert.showsSuppressionButton = suppressible
        alert.suppressionButton?.title = "Don’t ask again"

        // A request can come from a hotkey or the menu bar while another app
        // is in front. (A guard screen is dismissed by its caller first: a
        // modal alert cannot be raised above it.)
        NSApp.activate(ignoringOtherApps: true)

        let response = alert.runModal()
        return Answer(
            confirmed: response == .alertSecondButtonReturn,
            suppress: alert.suppressionButton?.state == .on
        )
    }
}
