import FocusLockCore
import XCTest

final class TimerEngineTests: XCTestCase {
    func testFocusTransitionsToBreakThenBreakEndedAndSavesFocusHistory() throws {
        let directory = try temporaryDirectory()
        let stateStore = StateStore(baseDirectory: directory)
        let historyStore = SessionHistoryStore(baseDirectory: directory)
        let notifications = NoopNotificationService()
        let start = Date(timeIntervalSince1970: 1_000)
        let engine = TimerEngine(
            stateStore: stateStore,
            historyStore: historyStore,
            notificationService: notifications,
            clock: { start }
        )

        engine.startFocus(
            focusMinutes: 25,
            breakMinutes: 5,
            blockedAppsCount: 3,
            strictMode: true,
            now: start
        )

        XCTAssertEqual(engine.snapshot.phase, .focus)
        XCTAssertEqual(Int(engine.snapshot.remainingSeconds), 1_500)

        engine.refresh(now: start.addingTimeInterval(1_501))

        XCTAssertEqual(engine.snapshot.phase, .break)
        XCTAssertEqual(historyStore.loadHistory().count, 1)
        XCTAssertEqual(historyStore.loadHistory().first?.durationMinutes, 25)

        engine.refresh(now: start.addingTimeInterval(1_801))

        XCTAssertEqual(engine.snapshot.phase, .breakEnded)
        XCTAssertEqual(stateStore.loadSessionState()?.state, .breakEnded)

        let history = historyStore.loadHistory()
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history.first?.status, .completed)
        XCTAssertEqual(history.first?.durationMinutes, 25)
        XCTAssertEqual(history.first?.blockedAppsCount, 3)
        XCTAssertEqual(history.first?.strictMode, true)
        XCTAssertEqual(notifications.events, ["focusStarted:25", "breakStarted:5", "breakEnded"], "each moment gets one banner")
    }

    func testRelaunchDuringFocusLogsAbandonedSessionAndStartsFresh() throws {
        let directory = try temporaryDirectory()
        let stateStore = StateStore(baseDirectory: directory)
        let historyStore = SessionHistoryStore(baseDirectory: directory)
        let notifications = NoopNotificationService()
        let start = Date(timeIntervalSince1970: 2_000)

        try stateStore.saveSessionState(SessionState(
            state: .focus,
            startedAt: start,
            focusMinutes: 25,
            breakMinutes: 5
        ))

        let engine = TimerEngine(
            stateStore: stateStore,
            historyStore: historyStore,
            notificationService: notifications,
            clock: { start.addingTimeInterval(600) }
        )

        // Quitting mid-focus ends the session: no resume, one abandoned entry.
        XCTAssertEqual(engine.snapshot.phase, .idle)
        XCTAssertNil(stateStore.loadSessionState())
        let history = historyStore.loadHistory()
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history.first?.status, .abandoned)
        XCTAssertEqual(history.first?.durationMinutes, 10)
    }

    func testAbandonedFocusDurationIsCappedAtFocusWindow() throws {
        let directory = try temporaryDirectory()
        let stateStore = StateStore(baseDirectory: directory)
        let historyStore = SessionHistoryStore(baseDirectory: directory)
        let notifications = NoopNotificationService()
        let start = Date(timeIntervalSince1970: 3_000)

        try stateStore.saveSessionState(SessionState(
            state: .focus,
            startedAt: start,
            focusMinutes: 25,
            breakMinutes: 5,
            blockedAppsCount: 2,
            strictMode: false
        ))

        // Relaunched long after the focus window would have ended; time spent
        // with Quietwhile closed must not inflate the recorded focus duration.
        let engine = TimerEngine(
            stateStore: stateStore,
            historyStore: historyStore,
            notificationService: notifications,
            clock: { start.addingTimeInterval(2_000) }
        )

        XCTAssertEqual(engine.snapshot.phase, .idle)
        XCTAssertNil(stateStore.loadSessionState())
        let history = historyStore.loadHistory()
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history.first?.status, .abandoned)
        XCTAssertEqual(history.first?.durationMinutes, 25)
    }

    func testRelaunchDuringBreakStartsFreshWithoutAbandonedEntry() throws {
        let directory = try temporaryDirectory()
        let stateStore = StateStore(baseDirectory: directory)
        let historyStore = SessionHistoryStore(baseDirectory: directory)
        let notifications = NoopNotificationService()
        let start = Date(timeIntervalSince1970: 5_000)

        // A break's focus was already recorded as completed before the break
        // began, so relaunching during a break records nothing new.
        try stateStore.saveSessionState(SessionState(
            state: .break,
            startedAt: start,
            focusMinutes: 25,
            breakMinutes: 5
        ))

        let engine = TimerEngine(
            stateStore: stateStore,
            historyStore: historyStore,
            notificationService: notifications,
            clock: { start.addingTimeInterval(1_600) }
        )

        XCTAssertEqual(engine.snapshot.phase, .idle)
        XCTAssertNil(stateStore.loadSessionState())
        XCTAssertTrue(historyStore.loadHistory().isEmpty)
    }

    func testRecordAbandonmentLogsAbandonedEntryOnQuit() throws {
        let directory = try temporaryDirectory()
        let stateStore = StateStore(baseDirectory: directory)
        let historyStore = SessionHistoryStore(baseDirectory: directory)
        let notifications = NoopNotificationService()
        let start = Date(timeIntervalSince1970: 6_000)
        let engine = TimerEngine(
            stateStore: stateStore,
            historyStore: historyStore,
            notificationService: notifications,
            clock: { start }
        )

        engine.startFocus(
            focusMinutes: 45,
            breakMinutes: 10,
            blockedAppsCount: 1,
            strictMode: false,
            now: start
        )

        let didRecord = engine.recordAbandonmentIfNeeded(now: start.addingTimeInterval(300))

        XCTAssertTrue(didRecord)
        XCTAssertNil(stateStore.loadSessionState())
        let history = historyStore.loadHistory()
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history.first?.status, .abandoned)
        XCTAssertEqual(history.first?.durationMinutes, 5)
    }

    func testCancelCreatesCancelledHistoryEntry() throws {
        let directory = try temporaryDirectory()
        let stateStore = StateStore(baseDirectory: directory)
        let historyStore = SessionHistoryStore(baseDirectory: directory)
        let notifications = NoopNotificationService()
        let start = Date(timeIntervalSince1970: 4_000)
        let engine = TimerEngine(
            stateStore: stateStore,
            historyStore: historyStore,
            notificationService: notifications,
            clock: { start }
        )

        engine.startFocus(
            focusMinutes: 45,
            breakMinutes: 10,
            blockedAppsCount: 1,
            strictMode: false,
            now: start
        )
        engine.stopSession(now: start.addingTimeInterval(600))

        let history = historyStore.loadHistory()
        XCTAssertEqual(engine.snapshot.phase, .cancelled)
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history.first?.status, .cancelled)
        XCTAssertEqual(history.first?.durationMinutes, 10)
        XCTAssertEqual(history.first?.focusMinutes, 45)
        XCTAssertEqual(history.first?.workedMinutes, 10)
    }

    func testWorkedMinutesNeverExceedThePlannedBlock() {
        let start = Date(timeIntervalSince1970: 4_000)
        let abandoned = SessionHistoryEntry(
            startedAt: start,
            endedAt: start.addingTimeInterval(3_600),
            focusMinutes: 25,
            breakMinutes: 5,
            status: .abandoned,
            blockedAppsCount: 0,
            strictMode: false
        )
        var completed = abandoned
        completed.status = .completed
        completed.endedAt = start.addingTimeInterval(600)

        XCTAssertEqual(abandoned.workedMinutes, 25)
        XCTAssertEqual(completed.workedMinutes, 25)
    }

    func testSnoozeExtendsBreakByTwoMinutes() throws {
        let directory = try temporaryDirectory()
        let stateStore = StateStore(baseDirectory: directory)
        let historyStore = SessionHistoryStore(baseDirectory: directory)
        let notifications = NoopNotificationService()
        let now = Date(timeIntervalSince1970: 5_000)
        let engine = TimerEngine(
            stateStore: stateStore,
            historyStore: historyStore,
            notificationService: notifications,
            clock: { now }
        )

        engine.startBreakExtension(
            minutes: 2,
            focusMinutes: 25,
            blockedAppsCount: 0,
            strictMode: false,
            now: now
        )

        XCTAssertEqual(engine.snapshot.phase, .break)
        XCTAssertEqual(Int(engine.snapshot.remainingSeconds), 120)

        engine.refresh(now: now.addingTimeInterval(121))

        XCTAssertEqual(engine.snapshot.phase, .breakEnded)
        XCTAssertTrue(notifications.events.contains("breakEnded"))
    }

    func testStartFocusFromBreakEndedStartsNewFocusSession() throws {
        let directory = try temporaryDirectory()
        let stateStore = StateStore(baseDirectory: directory)
        let historyStore = SessionHistoryStore(baseDirectory: directory)
        let notifications = NoopNotificationService()
        let now = Date(timeIntervalSince1970: 6_000)
        let engine = TimerEngine(
            stateStore: stateStore,
            historyStore: historyStore,
            notificationService: notifications,
            clock: { now }
        )

        try stateStore.saveSessionState(SessionState(
            state: .breakEnded,
            startedAt: now.addingTimeInterval(-1_800),
            focusMinutes: 25,
            breakMinutes: 5
        ))

        engine.refresh(now: now)
        engine.startFocus(
            focusMinutes: 25,
            breakMinutes: 5,
            blockedAppsCount: 2,
            strictMode: false,
            now: now
        )

        XCTAssertEqual(engine.snapshot.phase, .focus)
        XCTAssertEqual(stateStore.loadSessionState()?.state, .focus)
        XCTAssertTrue(notifications.events.contains("focusStarted:25"))
    }

    func testEndCycleReturnsToIdleFromBreakEnded() throws {
        let directory = try temporaryDirectory()
        let stateStore = StateStore(baseDirectory: directory)
        let historyStore = SessionHistoryStore(baseDirectory: directory)
        let notifications = NoopNotificationService()
        let now = Date(timeIntervalSince1970: 7_000)
        let engine = TimerEngine(
            stateStore: stateStore,
            historyStore: historyStore,
            notificationService: notifications,
            clock: { now }
        )

        try stateStore.saveSessionState(SessionState(
            state: .breakEnded,
            startedAt: now.addingTimeInterval(-1_800),
            focusMinutes: 25,
            breakMinutes: 5
        ))

        engine.refresh(now: now)
        engine.endCycle()

        XCTAssertEqual(engine.snapshot.phase, .idle)
        XCTAssertNil(stateStore.loadSessionState())
    }
}
