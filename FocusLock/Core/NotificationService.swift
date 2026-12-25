import Foundation
import UserNotifications

public protocol NotificationSending: AnyObject {
    func requestAuthorization()
    func focusStarted(minutes: Int)
    func focusCompleted()
    func breakStarted(minutes: Int, cycle: Int)
    func breakEnded()
    func sessionCancelled()
    func blockedAppHidden(name: String)
    func blockedAppQuit(name: String)
}

public final class NotificationService: NSObject, NotificationSending, UNUserNotificationCenterDelegate {
    private let center: UNUserNotificationCenter?

    /// What to suggest doing with a break, by block number and length. Set by
    /// the app, which owns the settings; `nil` sends the plain notice.
    public var breakSuggestion: ((_ cycle: Int, _ minutes: Int) -> BreakSuggestion?)?

    /// Whether the break after block `cycle` is the long one. Set by the app,
    /// which owns the settings.
    public var isLongBreak: ((_ cycle: Int) -> Bool)?

    /// True while the app plays its own chime when a timer runs out. The
    /// banners for those moments then arrive silently instead of on top of it.
    /// Asked separately for the end of a focus block and of a break, which
    /// can each have their own sound, or none.
    public var appPlaysTimerEndSound: ((_ breakEnded: Bool) -> Bool)?

    private var focusEndNeedsSound: Bool {
        !(appPlaysTimerEndSound?(false) ?? false)
    }

    private var breakEndNeedsSound: Bool {
        !(appPlaysTimerEndSound?(true) ?? false)
    }

    public init(center: UNUserNotificationCenter? = nil) {
        self.center = center ?? Self.resolveCenter()
        super.init()
        self.center?.delegate = self
    }

    /// `UNUserNotificationCenter.current()` raises an uncatchable Objective-C
    /// exception ("bundleProxyForCurrentProcess is nil") when the process is not
    /// running from a real app bundle (for example, a bare command-line launch of
    /// the executable). That exception aborts the whole app before it can finish
    /// launching. Resolve the center only when a bundle context exists, and treat
    /// notifications as a no-op otherwise so the app never crashes on launch.
    private static func resolveCenter() -> UNUserNotificationCenter? {
        guard Bundle.main.bundleIdentifier != nil else {
            FocusLockLog.debug("notifications disabled: no app bundle context")
            return nil
        }
        return UNUserNotificationCenter.current()
    }

    public func requestAuthorization() {
        center?.requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    public func focusStarted(minutes: Int) {
        send(title: "Focus started", body: "\(minutes) minutes locked in.")
    }

    public func focusCompleted() {
        send(title: "Focus completed", body: "Nice work. Time for a break.", sound: focusEndNeedsSound)
    }

    public func breakStarted(minutes: Int, cycle: Int) {
        let label = isLongBreak?(cycle) == true ? "Long break" : "Break"
        if let suggestion = breakSuggestion?(cycle, minutes) {
            send(title: "\(label) · \(minutes) min — \(suggestion.title)", body: suggestion.detail, sound: focusEndNeedsSound)
        } else {
            send(title: "\(label) started", body: "\(minutes) minutes to reset.", sound: focusEndNeedsSound)
        }
    }

    public func eyeReminder() {
        send(title: BreakSuggestions.eyeReminder.title, body: BreakSuggestions.eyeReminder.detail, sound: false)
    }

    /// Sent a minute ahead, while there is still time to put it off.
    public func scheduleStartsSoon(name: String, detail: String) {
        send(title: "\(name) starts in a minute", body: detail)
    }

    public func notice(title: String, body: String, sound: Bool = true) {
        send(title: title, body: body, sound: sound)
    }

    public func breakEnded() {
        send(title: "Break is done.", body: "Time to get locked in again.", sound: breakEndNeedsSound)
    }

    public func sessionCancelled() {
        send(title: "Session cancelled", body: "Blocking has stopped.")
    }

    public func blockedAppHidden(name: String) {
        send(title: "\(name) is guarded during focus mode.", body: "It keeps running in the background.", sound: false)
    }

    public func blockedAppQuit(name: String) {
        send(title: "\(name) is guarded during focus mode.", body: "It was asked to quit.", sound: false)
    }

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    private func send(title: String, body: String, sound: Bool = true) {
        guard let center else {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = sound ? .default : nil

        let request = UNNotificationRequest(
            identifier: "quietwhile-\(UUID().uuidString)",
            content: content,
            trigger: nil
        )

        center.add(request)
    }
}

public final class NoopNotificationService: NotificationSending {
    public private(set) var events: [String] = []

    public init() {}

    public func requestAuthorization() {
        events.append("requestAuthorization")
    }

    public func focusStarted(minutes: Int) {
        events.append("focusStarted:\(minutes)")
    }

    public func focusCompleted() {
        events.append("focusCompleted")
    }

    public func breakStarted(minutes: Int, cycle: Int) {
        events.append("breakStarted:\(minutes)")
    }

    public func breakEnded() {
        events.append("breakEnded")
    }

    public func sessionCancelled() {
        events.append("sessionCancelled")
    }

    public func blockedAppHidden(name: String) {
        events.append("blockedAppHidden:\(name)")
    }

    public func blockedAppQuit(name: String) {
        events.append("blockedAppQuit:\(name)")
    }
}
