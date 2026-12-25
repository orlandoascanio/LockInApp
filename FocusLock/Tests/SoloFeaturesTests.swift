@testable import FocusLockCore
import XCTest

final class BlockedSiteTests: XCTestCase {
    func testGmailCoversWhereGmailActuallyLives() {
        let gmail = BlockedSite(pattern: "gmail.com")
        XCTAssertTrue(gmail.matches(URL(string: "https://mail.google.com/mail/u/0/#inbox")!))
        XCTAssertTrue(gmail.matches(URL(string: "https://gmail.com/")!))
        // The rest of Google stays reachable.
        XCTAssertFalse(gmail.matches(URL(string: "https://docs.google.com/document/d/1")!))
        XCTAssertFalse(gmail.matches(URL(string: "https://www.google.com/search?q=gmail")!))

        XCTAssertTrue(BlockedSite(pattern: "twitter.com").matches(URL(string: "https://x.com/home")!))
        XCTAssertTrue(BlockedSite(pattern: "x.com").matches(URL(string: "https://twitter.com/home")!))
    }

    func testShortAddressesCoverTheSiteTheyOpen() throws {
        let shared = try XCTUnwrap(BlockedSite(input: "https://youtu.be/dQw4w9WgXcQ"))
        XCTAssertTrue(shared.matches(URL(string: "https://www.youtube.com/watch?v=dQw4w9WgXcQ")!))
        XCTAssertTrue(BlockedSite(pattern: "hotmail.com").matches(URL(string: "https://outlook.live.com/mail/0/")!))
        XCTAssertTrue(BlockedSite(pattern: "fb.com").matches(URL(string: "https://www.facebook.com/")!))
        XCTAssertTrue(BlockedSite(pattern: "discord.gg").matches(URL(string: "https://discord.com/channels/@me")!))
    }

    func testNormalizesWhateverIsPasted() {
        XCTAssertEqual(SitePattern.normalize("YouTube.com"), "youtube.com")
        XCTAssertEqual(SitePattern.normalize("https://www.youtube.com/"), "youtube.com")
        XCTAssertEqual(SitePattern.normalize("reddit.com/r/all/?sort=top#x"), "reddit.com/r/all")
        // A pasted link means the site, not the one video it points at.
        XCTAssertEqual(SitePattern.normalize("https://www.YouTube.com/watch?v=abc"), "youtube.com")
        XCTAssertEqual(SitePattern.normalize(" news.ycombinator.com:443 "), "news.ycombinator.com")
        XCTAssertNil(SitePattern.normalize("localhost"))
        XCTAssertNil(SitePattern.normalize("not a site"))
        XCTAssertNil(SitePattern.normalize("ftp://example.com"))
        XCTAssertNil(SitePattern.normalize(""))
    }

    func testHostCoversSubdomainsButNotLookalikes() {
        let site = BlockedSite(pattern: "youtube.com")
        XCTAssertTrue(site.matches(URL(string: "https://www.youtube.com/watch?v=1")!))
        XCTAssertTrue(site.matches(URL(string: "https://m.youtube.com/")!))
        XCTAssertFalse(site.matches(URL(string: "https://notyoutube.com/")!))
        XCTAssertFalse(site.matches(URL(string: "https://youtube.com.evil.io/")!))
        XCTAssertFalse(site.matches(URL(string: "file:///youtube.com")!))
    }

    func testPathPatternCoversOnlyThatSection() {
        let site = BlockedSite(pattern: "reddit.com/r/all")
        XCTAssertTrue(site.matches(URL(string: "https://www.reddit.com/r/all")!))
        XCTAssertTrue(site.matches(URL(string: "https://reddit.com/r/all/top")!))
        XCTAssertFalse(site.matches(URL(string: "https://reddit.com/r/allergies")!))
        XCTAssertFalse(site.matches(URL(string: "https://reddit.com/r/swift")!))
    }

    func testSuggestsTheWholeSiteOfAnUnguardedPage() {
        let video = URL(string: "https://www.youtube.com/watch?v=abc")!
        XCTAssertEqual(BlockedSite.suggestion(for: video, among: []), "youtube.com")
        XCTAssertEqual(BlockedSite.suggestion(for: URL(string: "https://m.youtube.com/")!, among: []), "m.youtube.com")
        XCTAssertNil(BlockedSite.suggestion(for: URL(string: "data:text/html,Not%20now")!, among: []))
    }

    func testSuggestsNothingForAPageAlreadyOnTheList() {
        let video = URL(string: "https://m.youtube.com/watch?v=abc")!
        XCTAssertNil(BlockedSite.suggestion(for: video, among: [BlockedSite(pattern: "youtube.com")]))
        XCTAssertNil(BlockedSite.suggestion(for: URL(string: "https://mail.google.com/")!, among: [BlockedSite(pattern: "gmail.com")]))
        // Switched off is still on the list; adding it again would only fail.
        XCTAssertNil(BlockedSite.suggestion(for: video, among: [BlockedSite(pattern: "m.youtube.com", isEnabled: false)]))
        // Guarding one section doesn't guard the rest of the site.
        let swift = URL(string: "https://www.reddit.com/r/swift")!
        XCTAssertEqual(BlockedSite.suggestion(for: swift, among: [BlockedSite(pattern: "reddit.com/r/all")]), "reddit.com")
    }
}

final class ScheduleEvaluatorTests: XCTestCase {
    private var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }()

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    func testWeekdayMorningWindow() {
        let schedule = FocusSchedule(weekdays: FocusSchedule.weekdaysOnly, startMinute: 540, endMinute: 720)
        // 2026-09-28 is a Monday, 2026-09-27 a Sunday.
        XCTAssertNotNil(ScheduleEvaluator.activeOccurrence(in: [schedule], at: date(2026, 9, 28, 9, 30), calendar: calendar))
        XCTAssertNil(ScheduleEvaluator.activeOccurrence(in: [schedule], at: date(2026, 9, 28, 8, 59), calendar: calendar))
        XCTAssertNil(ScheduleEvaluator.activeOccurrence(in: [schedule], at: date(2026, 9, 28, 12, 0), calendar: calendar))
        XCTAssertNil(ScheduleEvaluator.activeOccurrence(in: [schedule], at: date(2026, 9, 27, 10), calendar: calendar))
    }

    func testOvernightWindowRunsPastMidnight() {
        // Friday 22:00 to 02:00.
        let schedule = FocusSchedule(weekdays: [6], startMinute: 22 * 60, endMinute: 2 * 60)
        let saturdayOne = date(2026, 10, 3, 1)
        let occurrence = ScheduleEvaluator.activeOccurrence(in: [schedule], at: saturdayOne, calendar: calendar)
        XCTAssertEqual(occurrence?.start, date(2026, 10, 2, 22))
        XCTAssertEqual(occurrence?.end, date(2026, 10, 3, 2))
        XCTAssertNil(ScheduleEvaluator.activeOccurrence(in: [schedule], at: date(2026, 10, 3, 22, 30), calendar: calendar))
    }

    func testDisabledAndEmptySchedulesNeverRun() {
        var disabled = FocusSchedule(weekdays: [2], startMinute: 0, endMinute: 23 * 60)
        disabled.isEnabled = false
        let noDays = FocusSchedule(weekdays: [], startMinute: 0, endMinute: 23 * 60)
        XCTAssertNil(ScheduleEvaluator.activeOccurrence(in: [disabled, noDays], at: date(2026, 9, 28, 10), calendar: calendar))
    }

    func testNextOccurrenceSkipsTheWeekend() {
        let schedule = FocusSchedule(weekdays: FocusSchedule.weekdaysOnly, startMinute: 540, endMinute: 720)
        let fridayAfternoon = date(2026, 10, 2, 15)
        let next = ScheduleEvaluator.nextOccurrence(in: [schedule], after: fridayAfternoon, calendar: calendar)
        XCTAssertEqual(next?.start, date(2026, 10, 5, 9))
    }

    func testWindowKeepsWallClockTimesAcrossDaylightSaving() {
        // US clocks go back on 2026-11-01.
        let schedule = FocusSchedule(weekdays: [1], startMinute: 540, endMinute: 720)
        let occurrence = ScheduleEvaluator.activeOccurrence(in: [schedule], at: date(2026, 11, 1, 9, 5), calendar: calendar)
        XCTAssertEqual(calendar.component(.hour, from: occurrence!.start), 9)
        XCTAssertEqual(calendar.component(.hour, from: occurrence!.end), 12)
    }

    func testOccurrenceKeyDiffersBetweenDays() {
        let schedule = FocusSchedule(weekdays: FocusSchedule.weekdaysOnly, startMinute: 540, endMinute: 720)
        let monday = ScheduleEvaluator.activeOccurrence(in: [schedule], at: date(2026, 9, 28, 10), calendar: calendar)
        let tuesday = ScheduleEvaluator.activeOccurrence(in: [schedule], at: date(2026, 9, 29, 10), calendar: calendar)
        XCTAssertNotEqual(monday?.key, tuesday?.key)
    }
}

final class StrictModeTests: XCTestCase {
    func testLockHoldsOnlyDuringStrictFocus() {
        XCTAssertTrue(StrictPolicy.isLocked(phase: .focus, sessionIsStrict: true))
        XCTAssertFalse(StrictPolicy.isLocked(phase: .break, sessionIsStrict: true))
        XCTAssertFalse(StrictPolicy.isLocked(phase: .focus, sessionIsStrict: false))
        XCTAssertFalse(StrictPolicy.allows(.endSession, phase: .focus, sessionIsStrict: true))
        XCTAssertTrue(StrictPolicy.allows(.endSession, phase: .breakEnded, sessionIsStrict: true))
    }

    func testEscapeNeedsTheSentenceThenTheWait() {
        var escape = StrictEscape(waitSeconds: 120)
        let start = Date(timeIntervalSince1970: 0)

        XCTAssertFalse(escape.request(typed: "let me out", at: start))
        XCTAssertNil(escape.remaining(at: start))

        XCTAssertTrue(escape.request(typed: "  i am ending THIS focus block early on purpose. ", at: start))
        XCTAssertEqual(escape.remaining(at: start.addingTimeInterval(30)), 90)
        XCTAssertFalse(escape.isReady(at: start.addingTimeInterval(119)))
        XCTAssertTrue(escape.isReady(at: start.addingTimeInterval(120)))
    }

    func testRetypingDoesNotRestartTheWait() {
        var escape = StrictEscape(waitSeconds: 120)
        let start = Date(timeIntervalSince1970: 0)
        escape.request(typed: StrictEscape.phrase, at: start)
        escape.request(typed: StrictEscape.phrase, at: start.addingTimeInterval(100))
        XCTAssertEqual(escape.remaining(at: start.addingTimeInterval(100)), 20)

        escape.cancel()
        XCTAssertNil(escape.remaining(at: start.addingTimeInterval(100)))
    }

    func testMissingWordDoesNotCount() {
        XCTAssertFalse(StrictEscape.accepts("I am ending this block early on purpose"))
    }
}

final class BreakSuggestionTests: XCTestCase {
    private typealias Context = BreakSuggestions.Context

    private func kind(_ context: Context, _ settings: BreakSuggestionSettings = BreakSuggestionSettings()) -> BreakSuggestionKind? {
        BreakSuggestions.suggestion(for: context, settings: settings)?.kind
    }

    func testShortBreaksLeanTowardsBreathingOrEyes() {
        for cycle in 1...2 {
            for minutes in [2, 5] {
                XCTAssertTrue([.breathe, .eyes].contains(kind(Context(cycle: cycle, breakMinutes: minutes))))
            }
        }
    }

    func testLongBreaksLeanTowardsAWalk() {
        XCTAssertEqual(kind(Context(cycle: 1, breakMinutes: 10)), .walk)
        XCTAssertEqual(kind(Context(cycle: 2, breakMinutes: 15)), .walk)
    }

    func testALongRunOfBlocksAsksForMoving() {
        for cycle in BreakSuggestions.longRunBlocks...8 {
            for minutes in [3, 5, 7, 15] {
                let picked = kind(Context(cycle: cycle, breakMinutes: minutes))
                XCTAssertTrue(picked?.isMovement == true, "cycle \(cycle), \(minutes) min gave \(String(describing: picked))")
            }
        }
        // A walk needs a break long enough to take one.
        XCTAssertNotEqual(kind(Context(cycle: 4, breakMinutes: 3)), .walk)
    }

    func testNeverTheSameTwiceRunning() {
        let settings = BreakSuggestionSettings()
        for cycle in 1...12 {
            for minutes in [2, 5, 7, 10, 20] {
                var previous: BreakSuggestionKind?
                for _ in 0..<6 {
                    let next = kind(Context(cycle: cycle, breakMinutes: minutes, previous: previous), settings)
                    XCTAssertNotNil(next)
                    XCTAssertNotEqual(next, previous)
                    previous = next
                }
            }
        }
    }

    func testAnotherOneCyclesThroughWhatIsLeft() {
        var passedOver: Set<BreakSuggestionKind> = []
        var seen: [BreakSuggestionKind] = []
        for _ in 0..<BreakSuggestionKind.allCases.count {
            let next = kind(Context(cycle: 1, breakMinutes: 7, passedOver: passedOver))!
            XCTAssertFalse(seen.contains(next))
            seen.append(next)
            passedOver.insert(next)
        }
        XCTAssertEqual(Set(seen), Set(BreakSuggestionKind.allCases))
        // Once everything has been passed over, it starts again.
        XCTAssertNotNil(kind(Context(cycle: 1, breakMinutes: 7, passedOver: passedOver)))
    }

    func testOnlyOneKindStillRepeats() {
        var settings = BreakSuggestionSettings()
        settings.kinds = [.water]
        XCTAssertEqual(kind(Context(cycle: 3, breakMinutes: 5, previous: .water, passedOver: [.water]), settings), .water)
    }

    /// The guide acts out the count the words promise, so each breathing
    /// suggestion carries its own.
    func testEachBreathingSuggestionCarriesItsOwnCount() {
        let first = BreakSuggestions.suggestion(of: .breathe, cycle: 1)
        let second = BreakSuggestions.suggestion(of: .breathe, cycle: 2)
        XCTAssertEqual(first?.title, "Box breathing")
        XCTAssertEqual(first?.breathing, .box)
        XCTAssertEqual(second?.title, "Long exhale")
        XCTAssertEqual(second?.breathing, .longExhale)
        XCTAssertNil(BreakSuggestions.suggestion(of: .water, cycle: 1)?.breathing)
    }

    func testBreathingCounts() {
        XCTAssertEqual(BreathingPattern.box.count, "4·4·4·4")
        XCTAssertEqual(BreathingPattern.box.duration, 64)
        XCTAssertEqual(BreathingPattern.longExhale.count, "4·8")
        XCTAssertEqual(BreathingPattern.longExhale.duration, 60)
    }

    func testBoxBreathingStepsThroughTheFourSides() {
        let steps = [0, 4, 8, 12].map { BreathingPattern.box.moment(at: TimeInterval($0)).step }
        XCTAssertEqual(steps, [.breatheIn, .holdFull, .breatheOut, .holdEmpty])
    }

    func testLongExhaleSkipsTheHoldsItDoesNotHave() {
        let pattern = BreathingPattern.longExhale
        XCTAssertEqual(pattern.moment(at: 3.5).step, .breatheIn)
        let out = pattern.moment(at: 4)
        XCTAssertEqual(out.step, .breatheOut)
        XCTAssertEqual(out.secondsLeft, 8)
        XCTAssertEqual(pattern.moment(at: 12).step, .breatheIn)
        XCTAssertEqual(pattern.moment(at: 12).round, 2)
    }

    func testBreathingEndsInItsLastRound() {
        for pattern in [BreathingPattern.box, .longExhale] {
            for elapsed in [pattern.duration, pattern.duration + 30] {
                let end = pattern.moment(at: elapsed)
                XCTAssertEqual(end.round, pattern.rounds)
                XCTAssertEqual(end.secondsLeft, 1)
            }
            XCTAssertEqual(pattern.moment(at: -1).round, 1)
        }
    }

    func testEveryoneWithAllSixOnGetsPushUpsAndSquats() throws {
        let allSix = #"{"enabled":true,"kinds":["breathe","eyes","posture","stretch","walk","water"]}"#
        let upgraded = try JSONDecoder().decode(BreakSuggestionSettings.self, from: Data(allSix.utf8))
        XCTAssertTrue(upgraded.kinds.isSuperset(of: [.pushups, .squats]))

        let chosen = #"{"enabled":true,"kinds":["water","walk"]}"#
        let kept = try JSONDecoder().decode(BreakSuggestionSettings.self, from: Data(chosen.utf8))
        XCTAssertEqual(kept.kinds, [.water, .walk])
    }

    func testOffOrEmptyGivesNothing() {
        var settings = BreakSuggestionSettings()
        settings.enabled = false
        XCTAssertNil(BreakSuggestions.suggestion(forCycle: 1, breakMinutes: 5, settings: settings))
        settings.enabled = true
        settings.kinds = [.walk]
        XCTAssertNil(BreakSuggestions.suggestion(forCycle: 1, breakMinutes: 2, settings: settings))
    }

    func testUnknownKindsFromANewerBuildAreDropped() throws {
        let json = #"{"enabled":true,"kinds":["water","levitate"],"eyeReminderDuringFocus":true}"#
        let settings = try JSONDecoder().decode(BreakSuggestionSettings.self, from: Data(json.utf8))
        XCTAssertEqual(settings.kinds, [.water])
        XCTAssertTrue(settings.eyeReminderDuringFocus)
    }
}

final class HotkeySettingsTests: XCTestCase {
    func testAssigningATakenComboMovesIt() {
        var settings = HotkeySettings()
        let startCombo = settings.start
        settings.assign(startCombo, to: .skip)
        XCTAssertNil(settings.start)
        XCTAssertEqual(settings.skip, startCombo)
    }

    func testClearedShortcutStaysClearedButMissingOnesGetDefaults() throws {
        var settings = HotkeySettings()
        settings.stop = nil
        let data = try JSONEncoder().encode(settings)
        let decoded = try JSONDecoder().decode(HotkeySettings.self, from: data)
        XCTAssertNil(decoded.stop)
        XCTAssertNotNil(decoded.start)

        let legacy = try JSONDecoder().decode(HotkeySettings.self, from: Data(#"{"enabled":false}"#.utf8))
        XCTAssertFalse(legacy.enabled)
        XCTAssertEqual(legacy.start, HotkeySettings().start)
    }

    func testShortcutsSavedBeforeExtendAndShowGetTheirDefaults() throws {
        let saved = #"{"enabled":true,"start":null,"stop":{"keyCode":14,"modifiers":6400},"skip":null}"#
        let decoded = try JSONDecoder().decode(HotkeySettings.self, from: Data(saved.utf8))
        XCTAssertNil(decoded.start)
        XCTAssertEqual(decoded.extend, HotkeySettings().extend)
        XCTAssertEqual(decoded.show, HotkeySettings().show)
    }

    func testEveryDefaultShortcutIsUsableAndDistinct() {
        let combos = HotkeyAction.allCases.compactMap { HotkeySettings()[$0] }
        XCTAssertEqual(combos.count, HotkeyAction.allCases.count)
        XCTAssertTrue(combos.allSatisfy(\.isUsable))
        XCTAssertEqual(Set(combos).count, combos.count)
    }

    func testComboWithoutACommandModifierIsNotUsable() {
        XCTAssertFalse(KeyCombo(keyCode: 1, modifiers: KeyCombo.shift).isUsable)
        XCTAssertTrue(KeyCombo(keyCode: 1, modifiers: KeyCombo.option).isUsable)
        XCTAssertEqual(KeyCombo(keyCode: 1, modifiers: KeyCombo.control | KeyCombo.option | KeyCombo.command).modifierSymbols, "⌃⌥⌘")
    }
}

final class ConfigMigrationTests: XCTestCase {
    func testGoalsAndCategoriesComeAcrossFromStreamSettings() throws {
        let json = """
        {"focusMinutes":25,"breakMinutes":5,"blockerMode":"guard","blockedApps":[],
         "stream":{"enabled":true,"goal":"Ship v1","category":"Coding",
                   "categories":["Study","Coding","Side project"],"twitchChannel":"someone"}}
        """
        let config = try JSONDecoder().decode(AppConfig.self, from: Data(json.utf8))
        XCTAssertEqual(config.task.goal, "Ship v1")
        XCTAssertEqual(config.task.category, "Coding")
        XCTAssertEqual(config.task.categories, ["Study", "Coding", "Side project"])
        XCTAssertFalse(config.strict.enabled)
        XCTAssertTrue(config.schedules.isEmpty)
        XCTAssertTrue(config.hotkeys.enabled)
    }

    func testACategoryKeepsItsPlaceWhenOthersAreAdded() {
        var task = FocusTaskSettings()
        let before = task.categories.map { task.position(ofCategory: $0) }
        task.addCategory("Reading")
        XCTAssertEqual(task.position(ofCategory: "Reading"), before.count)
        XCTAssertEqual(task.categories.dropLast().map { task.position(ofCategory: $0) }, before)
        // Typed again in another case, it is the same category.
        task.addCategory("CODING")
        XCTAssertEqual(task.category, "Coding")
        XCTAssertEqual(task.position(ofCategory: "coding"), task.position(ofCategory: "Coding"))
        XCTAssertNil(task.position(ofCategory: "Gone"))
        XCTAssertNil(task.position(ofCategory: ""))
    }

    func testOneUnreadableSectionDoesNotResetTheRest() throws {
        let json = """
        {"focusMinutes":40,"breakMinutes":8,"blockerMode":"hideOnly","blockedApps":[],
         "schedules":"garbage","strict":{"enabled":true}}
        """
        let config = try JSONDecoder().decode(AppConfig.self, from: Data(json.utf8))
        XCTAssertEqual(config.focusMinutes, 40)
        XCTAssertEqual(config.blockerMode, .hideOnly)
        XCTAssertTrue(config.strict.enabled)
        XCTAssertTrue(config.schedules.isEmpty)
    }

    func testAppearanceDefaultsToSystemAndIgnoresUnknownValues() throws {
        let old = try JSONDecoder().decode(AppConfig.self, from: Data(#"{"focusMinutes":25}"#.utf8))
        XCTAssertEqual(old.appearance, .system)
        let future = try JSONDecoder().decode(AppConfig.self, from: Data(#"{"appearance":"sepia"}"#.utf8))
        XCTAssertEqual(future.appearance, .system)
        var config = AppConfig()
        config.appearance = .dark
        let roundTrip = try JSONDecoder().decode(AppConfig.self, from: JSONEncoder().encode(config))
        XCTAssertEqual(roundTrip.appearance, .dark)
    }

    func testOldHistoryWithSharedFlagStillDecodes() throws {
        let line = #"{"blockedAppsCount":0,"breakMinutes":5,"endedAt":"2026-01-01T10:25:00Z","focusMinutes":25,"id":"0B8E6D1E-6F7B-4C7E-9A33-7E6A3C5B8D21","startedAt":"2026-01-01T10:00:00Z","status":"completed","strictMode":false,"task":{"category":"Study","goal":"Read","id":"7C1E0C3A-2B1D-4E7A-8F0B-1B2C3D4E5F60","shared":true}}"#
        let entry = try FocusLockJSONCoding.decoder.decode(SessionHistoryEntry.self, from: Data(line.utf8))
        XCTAssertEqual(entry.task?.goal, "Read")
    }
}

final class RunRecapTests: XCTestCase {
    private func entry(_ minutesAfter: Double, focus: Int, category: String, goal: String,
                       status: SessionHistoryStatus = .completed, outcome: CheckInOutcome? = nil) -> SessionHistoryEntry {
        let start = Date(timeIntervalSince1970: 10_000 + minutesAfter * 60)
        return SessionHistoryEntry(
            startedAt: start,
            endedAt: start.addingTimeInterval(TimeInterval(focus * 60)),
            focusMinutes: focus,
            breakMinutes: 5,
            status: status,
            blockedAppsCount: 0,
            strictMode: false,
            task: SessionTask(goal: goal, category: category),
            checkIn: outcome.map { SessionCheckIn(outcome: $0, note: "") }
        )
    }

    func testSumsOnlyThisRunsCompletedBlocks() {
        let history = [
            entry(-100, focus: 25, category: "Old", goal: "Before"),
            entry(0, focus: 50, category: "Coding", goal: "Ship v1"),
            entry(60, focus: 50, category: "Coding", goal: "Ship v1", outcome: .done),
            entry(120, focus: 25, category: "Writing", goal: "Post"),
            entry(150, focus: 25, category: "Writing", goal: "Post", status: .cancelled)
        ]
        let recap = RunRecap.make(from: history, since: Date(timeIntervalSince1970: 10_000))
        XCTAssertEqual(recap.blocks, 3)
        XCTAssertEqual(recap.focusMinutes, 125)
        XCTAssertEqual(recap.categories.map(\.name), ["Coding", "Writing"])
        XCTAssertEqual(recap.goalsDone, 1)
        XCTAssertEqual(recap.text, """
        Quietwhile recap · 3 blocks · 2h 5m focused
        Coding 1h 40m · Writing 25m
        ✓ Ship v1
        – Post
        """)
    }
}

final class TimerStrictAndSkipTests: XCTestCase {
    private func makeEngine(_ directory: URL, at date: Date) -> (TimerEngine, StateStore, SessionHistoryStore) {
        let stateStore = StateStore(baseDirectory: directory)
        let historyStore = SessionHistoryStore(baseDirectory: directory)
        let engine = TimerEngine(
            stateStore: stateStore,
            historyStore: historyStore,
            notificationService: NoopNotificationService(),
            clock: { date }
        )
        return (engine, stateStore, historyStore)
    }

    func testStrictSessionResumesAfterRelaunchInsteadOfBeingAbandoned() throws {
        let directory = try temporaryDirectory()
        let start = Date(timeIntervalSince1970: 50_000)
        try StateStore(baseDirectory: directory).saveSessionState(SessionState(
            state: .focus, startedAt: start, focusMinutes: 25, breakMinutes: 5, strictMode: true
        ))

        let (engine, stateStore, historyStore) = makeEngine(directory, at: start.addingTimeInterval(600))

        XCTAssertEqual(engine.snapshot.phase, .focus)
        XCTAssertTrue(engine.snapshot.isStrict)
        XCTAssertEqual(Int(engine.snapshot.remainingSeconds), 900)
        XCTAssertEqual(stateStore.loadSessionState()?.state, .focus)
        XCTAssertTrue(historyStore.loadHistory().isEmpty)
    }

    func testStrictBlockThatEndedWhileClosedStillGetsItsBreak() throws {
        let directory = try temporaryDirectory()
        let start = Date(timeIntervalSince1970: 50_000)
        try StateStore(baseDirectory: directory).saveSessionState(SessionState(
            state: .focus, startedAt: start, focusMinutes: 25, breakMinutes: 5, strictMode: true
        ))

        let (engine, _, historyStore) = makeEngine(directory, at: start.addingTimeInterval(27 * 60))

        XCTAssertEqual(engine.snapshot.phase, .break)
        XCTAssertEqual(historyStore.loadHistory().first?.status, .completed)
    }

    func testStrictBlockIsNotPickedUpTheNextMorning() throws {
        let directory = try temporaryDirectory()
        let start = Date(timeIntervalSince1970: 50_000)
        try StateStore(baseDirectory: directory).saveSessionState(SessionState(
            state: .focus, startedAt: start, focusMinutes: 25, breakMinutes: 5, strictMode: true
        ))

        let (engine, stateStore, historyStore) = makeEngine(directory, at: start.addingTimeInterval(14 * 3600))

        XCTAssertEqual(engine.snapshot.phase, .idle)
        XCTAssertNil(stateStore.loadSessionState())
        XCTAssertEqual(historyStore.loadHistory().map(\.status), [.abandoned])
    }

    func testStrictRunWaitingAfterItsBreakIsDroppedOnRelaunch() throws {
        let directory = try temporaryDirectory()
        let start = Date(timeIntervalSince1970: 50_000)
        try StateStore(baseDirectory: directory).saveSessionState(SessionState(
            state: .breakEnded, startedAt: start, focusMinutes: 25, breakMinutes: 5, strictMode: true
        ))

        let (engine, stateStore, historyStore) = makeEngine(directory, at: start.addingTimeInterval(31 * 60))

        XCTAssertEqual(engine.snapshot.phase, .idle)
        XCTAssertNil(stateStore.loadSessionState())
        XCTAssertTrue(historyStore.loadHistory().isEmpty)
    }

    func testRelaxedSessionIsStillAbandonedOnRelaunch() throws {
        let directory = try temporaryDirectory()
        let start = Date(timeIntervalSince1970: 50_000)
        try StateStore(baseDirectory: directory).saveSessionState(SessionState(
            state: .focus, startedAt: start, focusMinutes: 25, breakMinutes: 5, strictMode: false
        ))

        let (engine, _, historyStore) = makeEngine(directory, at: start.addingTimeInterval(600))

        XCTAssertEqual(engine.snapshot.phase, .idle)
        XCTAssertEqual(historyStore.loadHistory().first?.status, .abandoned)
    }

    func testSkipFocusLogsTheMinutesWorkedAndStartsTheBreakNow() throws {
        let directory = try temporaryDirectory()
        let start = Date(timeIntervalSince1970: 60_000)
        let (engine, stateStore, historyStore) = makeEngine(directory, at: start)
        engine.startFocus(focusMinutes: 50, breakMinutes: 10, blockedAppsCount: 0, strictMode: false, now: start)

        let skipAt = start.addingTimeInterval(31 * 60 + 20)
        engine.skipFocus(now: skipAt)

        XCTAssertEqual(engine.snapshot.phase, .break)
        XCTAssertEqual(Int(engine.snapshot.remainingSeconds), 600)
        XCTAssertEqual(historyStore.loadHistory().first?.status, .completed)
        XCTAssertEqual(historyStore.loadHistory().first?.focusMinutes, 31)

        engine.refresh(now: skipAt.addingTimeInterval(601))
        XCTAssertEqual(engine.snapshot.phase, .breakEnded)
        XCTAssertEqual(stateStore.loadSessionState()?.focusMinutes, 50)
    }

    func testBlockThatRanOutAsleepLogsTheMinutesBeforeTheLidClosed() throws {
        let directory = try temporaryDirectory()
        let start = Date(timeIntervalSince1970: 60_000)
        let (engine, _, historyStore) = makeEngine(directory, at: start)
        engine.startFocus(focusMinutes: 50, breakMinutes: 10, blockedAppsCount: 0, strictMode: false, now: start)

        let sleptAt = start.addingTimeInterval(12 * 60)
        engine.endFocusAsleep(since: sleptAt, now: start.addingTimeInterval(3 * 3600))
        engine.refresh(now: start.addingTimeInterval(3 * 3600))

        XCTAssertEqual(engine.snapshot.phase, .breakEnded)
        XCTAssertEqual(historyStore.loadHistory().map(\.focusMinutes), [12])
        XCTAssertEqual(historyStore.loadHistory().first?.endedAt, sleptAt)
    }

    func testBlockWithTimeLeftCarriesOnAfterASleep() throws {
        let directory = try temporaryDirectory()
        let start = Date(timeIntervalSince1970: 60_000)
        let (engine, _, historyStore) = makeEngine(directory, at: start)
        engine.startFocus(focusMinutes: 50, breakMinutes: 10, blockedAppsCount: 0, strictMode: false, now: start)

        engine.endFocusAsleep(since: start.addingTimeInterval(12 * 60), now: start.addingTimeInterval(20 * 60))

        XCTAssertEqual(engine.snapshot.phase, .focus)
        XCTAssertTrue(historyStore.loadHistory().isEmpty)
    }

    func testSkipInTheFirstMinuteCountsAsCancelled() throws {
        let directory = try temporaryDirectory()
        let start = Date(timeIntervalSince1970: 70_000)
        let (engine, _, historyStore) = makeEngine(directory, at: start)
        engine.startFocus(focusMinutes: 25, breakMinutes: 0, blockedAppsCount: 0, strictMode: false, now: start)

        engine.skipFocus(now: start.addingTimeInterval(20))

        XCTAssertEqual(engine.snapshot.phase, .completed)
        XCTAssertEqual(historyStore.loadHistory().first?.status, .cancelled)
    }
}

final class WebsiteGuardTests: XCTestCase {
    private final class StubScripting: BrowserScripting {
        var url: Result<URL?, BrowserScriptError> = .success(nil)
        private(set) var redirects: [String] = []

        func currentURL(in browser: SupportedBrowser) -> Result<URL?, BrowserScriptError> { url }

        func redirect(_ browser: SupportedBrowser, from originalURL: String, to url: String) -> Bool {
            redirects.append(url)
            return true
        }

        func restore(_ browser: SupportedBrowser, matching blockedURL: String, to originalURL: String) -> Bool {
            true
        }
    }

    func testRedirectsAMatchingTab() {
        let scripting = StubScripting()
        scripting.url = .success(URL(string: "https://www.youtube.com/watch?v=1"))
        let guardian = WebsiteGuard(scripting: scripting, blockedPage: { site, _ in "blocked:\(site.pattern)" })

        let outcome = guardian.inspect(.chrome, sites: [BlockedSite(pattern: "youtube.com")], endsAt: nil)

        guard case .blocked(let visit) = outcome else { return XCTFail("expected a block") }
        XCTAssertEqual(visit.site.pattern, "youtube.com")
        XCTAssertEqual(scripting.redirects.count, 1)
        XCTAssertTrue(scripting.redirects[0].hasPrefix("blocked:youtube.com#quietwhile-"))
    }

    func testLeavesOtherSitesAlone() {
        let scripting = StubScripting()
        scripting.url = .success(URL(string: "https://developer.apple.com/"))
        let guardian = WebsiteGuard(scripting: scripting)

        guard case .clear = guardian.inspect(.safari, sites: [BlockedSite(pattern: "youtube.com")], endsAt: nil) else {
            return XCTFail("expected no block")
        }
        XCTAssertTrue(scripting.redirects.isEmpty)
    }

    func testReportsAMissingPermission() {
        let scripting = StubScripting()
        scripting.url = .failure(.notPermitted)
        let guardian = WebsiteGuard(scripting: scripting)

        guard case .denied = guardian.inspect(.arc, sites: [BlockedSite(pattern: "x.com")], endsAt: nil) else {
            return XCTFail("expected a permission problem")
        }
    }

    func testBlockedPageEscapesTheHost() {
        let html = BlockedPage.html(for: "<script>.com", until: nil)
        XCTAssertFalse(html.contains("<script>.com"))
        XCTAssertTrue(BlockedPage.dataURL(for: BlockedSite(pattern: "x.com"), until: nil).hasPrefix("data:text/html"))
    }

    func testRedirectScriptEscapesQuotes() {
        XCTAssertTrue(SupportedBrowser.safari.redirectScript(from: "https://example.com", to: #"a"b"#).contains(#""a\"b""#))
        XCTAssertTrue(SupportedBrowser.chrome.readScript.contains("active tab of front window"))
        XCTAssertTrue(SupportedBrowser.safari.readScript.contains("current tab of front window"))
    }
}

final class BreakActivityStoreTests: XCTestCase {
    private func directory() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    func testPickSurvivesARelaunchAndCountsOncePerBreak() throws {
        let base = try directory()
        let store = BreakActivityStore(baseDirectory: base)
        let key = BreakActivityStore.breakKey(sessionStartedAt: Date(timeIntervalSince1970: 1_000), cycle: 2)
        store.savePick(.init(breakKey: key, kind: .stretch))

        XCTAssertTrue(store.markDone(at: Date(timeIntervalSince1970: 2_000)))
        XCTAssertFalse(store.markDone(at: Date(timeIntervalSince1970: 2_010)))

        let reopened = BreakActivityStore(baseDirectory: base)
        XCTAssertEqual(reopened.pick?.kind, .stretch)
        XCTAssertEqual(reopened.pick?.done, true)
        XCTAssertEqual(reopened.count(of: .stretch, from: .distantPast), 1)
    }

    func testCountsTodayAndThisWeek() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let store = BreakActivityStore(baseDirectory: try directory())
        let iso = ISO8601DateFormatter()
        // Sunday 19 July to Saturday 25 July 2026.
        for (index, day) in ["2026-07-20T10:00:00Z", "2026-07-21T09:00:00Z", "2026-07-21T15:00:00Z", "2026-07-12T10:00:00Z"].enumerated() {
            store.savePick(.init(breakKey: "k\(index)", kind: .water))
            store.markDone(at: iso.date(from: day)!)
        }
        let now = iso.date(from: "2026-07-21T18:00:00Z")!

        XCTAssertEqual(store.countToday(of: .water, now: now, calendar: calendar), 2)
        XCTAssertEqual(store.countThisWeek(of: .water, now: now, calendar: calendar), 3)
        XCTAssertEqual(store.countThisWeek(of: .squats, now: now, calendar: calendar), 0)
    }
}
