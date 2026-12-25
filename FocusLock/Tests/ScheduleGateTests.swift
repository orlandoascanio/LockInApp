import XCTest
@testable import FocusLockCore

final class ScheduleGateTests: XCTestCase {
    private let nine = Date(timeIntervalSince1970: 1_800_000_000)

    private func at(_ seconds: TimeInterval) -> Date { nine.addingTimeInterval(seconds) }

    private func window(hours: Double = 8, strict: Bool = false) -> ScheduleOccurrence {
        ScheduleOccurrence(schedule: FocusSchedule(strict: strict), start: nine, end: at(hours * 3600))
    }

    func testWarnsInTheMinuteBeforeAndStartsOnTime() {
        var gate = ScheduleGate()
        let work = window()
        XCTAssertEqual(gate.stage(for: work, now: at(-61)), .waiting)
        XCTAssertEqual(gate.stage(for: work, now: at(-57)), .countdown(startsAt: nine))
        XCTAssertEqual(gate.stage(for: work, now: at(-1)), .countdown(startsAt: nine))
        XCTAssertEqual(gate.stage(for: work, now: nine), .start)
    }

    func testFindingAnOpenWindowStillGivesAWholeMinute() {
        var gate = ScheduleGate()
        let work = window()
        XCTAssertEqual(gate.stage(for: work, now: at(600)), .countdown(startsAt: at(660)))
        XCTAssertEqual(gate.stage(for: work, now: at(660)), .start)
    }

    func testBlocksAfterTheFirstDoNotWarn() {
        var gate = ScheduleGate()
        let work = window()
        gate.begin(work)
        XCTAssertEqual(gate.stage(for: work, now: at(1800)), .start)
        XCTAssertEqual(gate.stage(for: work, now: work.end), .waiting)

        let other = window()
        XCTAssertEqual(gate.stage(for: other, now: at(1800)), .countdown(startsAt: at(1860)))
    }

    func testPuttingItOffWarnsAgainBeforeItStarts() {
        var gate = ScheduleGate()
        let work = window()
        _ = gate.stage(for: work, now: at(-50))
        gate.hold(work, until: at(550))
        XCTAssertEqual(gate.stage(for: work, now: at(100)), .held(until: at(550)))
        XCTAssertEqual(gate.stage(for: work, now: at(491)), .countdown(startsAt: at(550)))
        XCTAssertEqual(gate.stage(for: work, now: at(550)), .start)
    }

    func testResumingAfterAStopWarnsAgain() {
        var gate = ScheduleGate()
        let work = window()
        gate.begin(work)
        gate.hold(work, until: at(3600))
        XCTAssertFalse(gate.hasBegun(work))
        XCTAssertEqual(gate.heldUntil(work, now: at(1800)), at(3600))
        XCTAssertEqual(gate.stage(for: work, now: at(3541)), .countdown(startsAt: at(3600)))
        XCTAssertNil(gate.heldUntil(work, now: at(3600)))
    }

    func testCountdownSleptThroughStartsOver() {
        var gate = ScheduleGate()
        let work = window()
        _ = gate.stage(for: work, now: at(-60))
        XCTAssertEqual(gate.stage(for: work, now: at(3600)), .countdown(startsAt: at(3660)))
    }

    func testNothingStartsAsTheWindowCloses() {
        var gate = ScheduleGate()
        let work = window(hours: 1)
        XCTAssertEqual(gate.stage(for: work, now: at(3570)), .waiting)
        XCTAssertTrue(ScheduleGate.canHold(work, minutes: 30, now: at(1700)))
        XCTAssertFalse(ScheduleGate.canHold(work, minutes: 30, now: at(1800)))
    }

    func testHoldSurvivesARelaunch() throws {
        var gate = ScheduleGate()
        let work = window()
        gate.hold(work, until: at(1800))
        let saved = try JSONDecoder().decode(ScheduleGate.Hold.self, from: JSONEncoder().encode(gate.hold))
        var relaunched = ScheduleGate(hold: saved)
        XCTAssertEqual(relaunched.stage(for: work, now: at(60)), .held(until: at(1800)))
    }

    func testPendingLooksAMinuteAhead() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        let schedule = FocusSchedule(startMinute: 540, endMinute: 720)
        let monday = calendar.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 9))!
        func pending(_ offset: TimeInterval) -> ScheduleOccurrence? {
            ScheduleEvaluator.pendingOccurrence(in: [schedule], at: monday.addingTimeInterval(offset), lead: 60, calendar: calendar)
        }
        XCTAssertNil(pending(-61))
        XCTAssertEqual(pending(-60)?.start, monday)
        // The same window, so a skip before it opens still counts once it has.
        XCTAssertEqual(pending(-60)?.key, pending(60)?.key)
    }

    func testStartersAreRunnable() {
        for starter in ScheduleStarter.all {
            let schedule = starter.makeSchedule()
            XCTAssertTrue(schedule.isEnabled)
            XCTAssertFalse(schedule.strict)
            XCTAssertEqual(schedule.weekdays, starter.weekdays)
            XCTAssertNotNil(ScheduleEvaluator.nextOccurrence(in: [schedule], after: nine))
        }
    }
}
