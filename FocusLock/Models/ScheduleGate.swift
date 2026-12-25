import Foundation

/// What a schedule should do about its next block right now.
public enum ScheduleStage: Equatable {
    /// Nothing yet, or no time left in the window to start anything.
    case waiting
    /// Put off by the person until this moment.
    case held(until: Date)
    /// Warned: focus starts at this moment unless it is put off or skipped.
    case countdown(startsAt: Date)
    case start
}

/// Decides when a schedule window may start focus. The first block of a window
/// is always announced a minute ahead, so nobody is put into a block, least of
/// all a strict one, without a chance to say no. The blocks after it follow
/// their breaks without asking again. Kept free of AppKit so it is testable.
public struct ScheduleGate: Equatable {
    public struct Hold: Codable, Equatable {
        public var key: String
        public var until: Date
    }

    private struct Countdown: Equatable {
        var key: String
        var startsAt: Date
    }

    public static let warningSeconds: TimeInterval = 60
    /// "In 10 minutes", from the warning.
    public static let delayMinutes = 10
    /// "Resume in 30 minutes", after stopping.
    public static let resumeMinutes = 30

    /// A countdown noticed a little late still ends on the hour.
    private static let shortestWarning: TimeInterval = 45
    /// A countdown that ran out longer ago than this was slept through.
    private static let staleAfter: TimeInterval = 10

    /// Saved by the app, so quitting doesn't lose what was asked for.
    public private(set) var hold: Hold?
    private var begunKey: String?
    private var countdown: Countdown?

    public init(hold: Hold? = nil) {
        self.hold = hold
    }

    public func hasBegun(_ occurrence: ScheduleOccurrence) -> Bool {
        begunKey == occurrence.key
    }

    public func heldUntil(_ occurrence: ScheduleOccurrence, now: Date) -> Date? {
        guard let hold, hold.key == occurrence.key, hold.until > now else { return nil }
        return hold.until
    }

    /// Whether putting it off this long still leaves time in the window.
    public static func canHold(_ occurrence: ScheduleOccurrence, minutes: Int, now: Date) -> Bool {
        now.addingTimeInterval(TimeInterval(minutes * 60)) < occurrence.end
    }

    public mutating func stage(for occurrence: ScheduleOccurrence, now: Date) -> ScheduleStage {
        if hasBegun(occurrence) {
            return occurrence.contains(now) ? .start : .waiting
        }

        let held = hold.flatMap { $0.key == occurrence.key ? $0.until : nil }
        let target = max(occurrence.start, held ?? occurrence.start)
        guard now >= target.addingTimeInterval(-Self.warningSeconds) else {
            countdown = nil
            return held == nil ? .waiting : .held(until: target)
        }

        if let countdown, countdown.key == occurrence.key {
            if now < countdown.startsAt { return .countdown(startsAt: countdown.startsAt) }
            if now.timeIntervalSince(countdown.startsAt) <= Self.staleAfter { return .start }
        }

        let startsAt = target.timeIntervalSince(now) >= Self.shortestWarning
            ? target
            : now.addingTimeInterval(Self.warningSeconds)
        guard startsAt < occurrence.end else {
            countdown = nil
            return .waiting
        }
        countdown = Countdown(key: occurrence.key, startsAt: startsAt)
        return .countdown(startsAt: startsAt)
    }

    /// A block has started in this window; the rest follow without a warning.
    public mutating func begin(_ occurrence: ScheduleOccurrence) {
        begunKey = occurrence.key
        hold = nil
        countdown = nil
    }

    /// Put off. It warns again before it starts.
    public mutating func hold(_ occurrence: ScheduleOccurrence, until: Date) {
        hold = Hold(key: occurrence.key, until: until)
        begunKey = nil
        countdown = nil
    }

    /// Stopped, or taken up again: whatever comes next starts with a warning.
    public mutating func reset() {
        hold = nil
        warnAgain()
    }

    /// Nobody was there to see the last warning, or they have been away since.
    public mutating func warnAgain() {
        begunKey = nil
        countdown = nil
    }

    public mutating func cancelCountdown() {
        countdown = nil
    }
}

/// A ready-made schedule, offered while there are none.
public struct ScheduleStarter: Equatable, Identifiable {
    public var name: String
    public var days: String
    public var weekdays: Set<Int>
    public var startMinute: Int
    public var endMinute: Int

    public var id: String { name }

    public func makeSchedule() -> FocusSchedule {
        FocusSchedule(name: name, weekdays: weekdays, startMinute: startMinute, endMinute: endMinute)
    }

    public static let all = [
        ScheduleStarter(name: "Weekday mornings", days: "Monday to Friday", weekdays: FocusSchedule.weekdaysOnly,
                        startMinute: 9 * 60, endMinute: 12 * 60),
        ScheduleStarter(name: "Evening study", days: "Monday to Thursday", weekdays: [2, 3, 4, 5],
                        startMinute: 19 * 60, endMinute: 21 * 60),
        ScheduleStarter(name: "Weekend mornings", days: "Saturday and Sunday", weekdays: [1, 7],
                        startMinute: 10 * 60, endMinute: 12 * 60)
    ]
}
