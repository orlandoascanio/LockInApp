import FocusLockCore
import SwiftUI

/// What you are doing, how long is left, and three controls under it, on one
/// centre line. The time, the ruler and the controls keep their places from
/// setting a block up to the end of its break; only what they say changes.
struct FocusPageView: View {
    @EnvironmentObject private var controller: MenuBarController
    @StateObject private var ruler = MinuteRulerModel()
    @State private var height: CGFloat = 0
    @State private var showsExactLength = false
    @State private var showsEscape = false
    /// While the goal is being typed, Return belongs to the text field.
    @State private var isTyping = false
    @State private var isChoosingCategory = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var phase: SessionPhase { controller.snapshot.phase }
    private var isRunning: Bool { controller.isSessionActive }
    private var tint: Color { phase == .break ? .flRest : .flAccentDeep }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    if let entry = controller.checkInEntry {
                        CheckInRow(entry: entry)
                            .id(entry.id)
                            .padding(.bottom, phase == .breakEnded ? 16 : 24)
                    }
                    if phase == .break {
                        BreakTitle()
                    } else {
                        BlockTitle(isChoosingCategory: $isChoosingCategory, onTypingChange: { typing in
                            isTyping = typing
                            if typing { isChoosingCategory = false }
                        })
                        // A second line of categories reaches over the time's
                        // empty top.
                        .zIndex(1)
                    }

                    time
                    MinuteRuler(model: ruler, tint: tint, isAdjustable: !isRunning, spokenValue: spokenMinutes)
                        .frame(maxWidth: 520)
                        .padding(.top, 2)

                    if phase == .break, let suggestion = controller.breakSuggestion {
                        breakGuide(suggestion).padding(.top, 12)
                    }

                    if controller.offersFirstDistraction {
                        FirstDistractionPrompt()
                            .frame(width: 400)
                            .padding(.top, 34)
                    } else {
                        BlockControls(minutes: shownMinutes, isTyping: isTyping, showsEscape: $showsEscape)
                            .padding(.top, phase == .break ? 18 : phase == .breakEnded ? 24 : 34)
                    }

                    notes
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 400)
                        .padding(.top, phase == .break || phase == .breakEnded ? 4 : 14)

                    if let recap = controller.lastRecap, !isRunning, phase != .breakEnded {
                        RecapRow(recap: recap)
                            .frame(maxWidth: 520)
                            .padding(.top, 14)
                    }
                }
                .padding(.horizontal, FLLayout.pageInset)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: height)
                // With no box to leave, a click anywhere else finishes typing,
                // and puts the categories away.
                .background {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            NSApp.keyWindow?.makeFirstResponder(nil)
                            isChoosingCategory = false
                        }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .onGeometryChange(for: CGFloat.self, of: \.size.height) { height = $0 }
            .flScrollEdges()

            // Until something is chosen, the prompt above asks for it.
            if !controller.offersFirstDistraction {
                GuardLine(permissions: controller.permissions)
                    .padding(.horizontal, FLLayout.pageInset)
                    .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $showsEscape) {
            StrictEscapeSheet()
                .environmentObject(controller)
        }
        .onAppear {
            ruler.onCommit = { controller.updateFocusMinutes($0) }
            ruler.follow(rulerValue, springing: false)
        }
        .onChange(of: isRunning) {
            // A shortcut or a schedule can start a block mid-edit.
            showsExactLength = false
            isTyping = false
            isChoosingCategory = false
        }
        .onChange(of: rulerValue) { _, value in ruler.follow(value, springing: true) }
        .onChange(of: ruler.isMoving) { _, moving in
            if !moving { ruler.follow(rulerValue, springing: true) }
        }
    }

    /// The notification offer, and the last confirmation or error.
    private var notes: some View {
        VStack(spacing: 14) {
            if phase == .focus {
                FirstBlockNotificationPrompt(permissions: controller.permissions)
            }
            if let message = controller.focusMessage {
                Text(message)
                    .font(FLTypography.callout)
                    .foregroundStyle(Color.flInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// The title already names it; here is only the doing.
    private func breakGuide(_ suggestion: BreakSuggestion) -> some View {
        BreakGuideView(
            suggestion: suggestion,
            isDone: controller.breakPick?.done == true,
            onDone: { controller.markBreakSuggestionDone() },
            onAnother: { withAnimation(reduceMotion ? nil : FLAnimation.standard) { controller.anotherBreakSuggestion() } }
        )
        .frame(maxWidth: suggestion.kind == .walk ? nil : 560)
    }

    // MARK: Time

    /// Minutes under the needle: what's left, or what Start would run.
    private var rulerValue: CGFloat {
        isRunning ? CGFloat(controller.snapshot.remainingSeconds / 60) : CGFloat(controller.config.focusMinutes)
    }

    /// The ruler's own reading while it is moved by hand. A length typed or
    /// picked shows at once, and the ruler catches up.
    private var shownMinutes: Int {
        !isRunning && ruler.isLeading ? ruler.minutes : controller.config.focusMinutes
    }

    private var shownTime: String {
        isRunning ? controller.displayCountdown : String(format: "%02d:00", shownMinutes)
    }

    private var spokenMinutes: String {
        let minutes = isRunning ? Int((controller.snapshot.remainingSeconds / 60).rounded(.up)) : shownMinutes
        return "\(minutes) minute\(minutes == 1 ? "" : "s")"
    }

    @ViewBuilder
    private var time: some View {
        if isRunning {
            digits.accessibilityLabel("\(spokenPhase), \(shownTime) remaining")
        } else {
            Button { showsExactLength = true } label: { digits }
                .buttonStyle(.plain)
                .help("Type an exact length")
                .popover(isPresented: $showsExactLength, arrowEdge: .top) { ExactLength() }
                .accessibilityLabel("\(spokenPhase), \(shownTime)")
                .accessibilityHint("Type an exact length")
        }
    }

    private var digits: some View {
        // A break has more to say; in a short window the time gives way.
        let size: CGFloat = phase == .break && height < 540 ? 92 : 136
        return Text(shownTime)
            .font(.system(size: size, weight: .semibold).monospacedDigit())
            // Digits this large sit too far apart at the default spacing.
            .tracking(-size * 0.035)
            .foregroundStyle(Color.flInk)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.vertical, -size * 0.05)
            // Tracking also trails the last digit; this puts the colon back
            // over the needle.
            .offset(x: -size * 0.0175)
            .contentShape(Rectangle())
    }

    /// The phase in words, for VoiceOver.
    private var spokenPhase: String {
        let focus = isRunning ? controller.snapshot.focusMinutes : shownMinutes
        let rest = isRunning ? controller.snapshot.breakMinutes : controller.config.breakMinutes
        let durations = "\(focus) minute focus, \(rest) minute break"
        switch phase {
        case .focus:
            return (controller.snapshot.isStrict ? "Strict focus, " : "Focus, ") + durations
        case .break:
            return "Break after block \(controller.snapshot.currentCycle)"
        case .breakEnded:
            return "Break ended"
        default:
            return (controller.nextBlockIsStrict ? "Ready, strict, " : "Ready, ") + durations
        }
    }
}

// MARK: - Title

/// What the block is for, as the page's title: typed where it is read.
private struct BlockTitle: View {
    @Binding var isChoosingCategory: Bool
    let onTypingChange: (Bool) -> Void
    @EnvironmentObject private var controller: MenuBarController
    @FocusState private var isEditing: Bool
    @FocusState private var isNamingFocused: Bool
    @State private var isNaming = false
    @State private var newCategory = ""

    var body: some View {
        VStack(spacing: 4) {
            if controller.isSessionActive {
                let task = controller.currentTask
                Text(task.goal.isEmpty ? "Focus" : task.goal)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.flInk)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 492, minHeight: 34)
                    .help(task.goal)
                Text(task.category)
                    .font(FLTypography.body)
                    .foregroundStyle(Color.flCategoryInk(controller.config.task.position(ofCategory: task.category)))
                    .frame(height: 24)
            } else {
                goalField
                if isNaming {
                    nameField
                } else {
                    CategoryPicker(isOpen: $isChoosingCategory) {
                        isChoosingCategory = false
                        isNaming = true
                    }
                }
            }
        }
        .onChange(of: isEditing || isNamingFocused) { _, typing in onTypingChange(typing) }
        .onChange(of: isChoosingCategory) { _, choosing in if choosing { isEditing = false } }
    }

    private var goalField: some View {
        let goal = controller.config.task.goal
        return ZStack {
            // At rest a long goal ends in an ellipsis, which a text field
            // can't draw, so the field only shows its text while you type.
            if !goal.isEmpty {
                Text(goal)
                    .foregroundStyle(Color.flInk)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .opacity(isEditing ? 0 : 1)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            TitleField(
                prompt: "What are you working on?",
                text: Binding(
                    get: { controller.config.task.goal },
                    set: { value in controller.updateTask { $0.goal = String(value.prefix(160)) } }
                ),
                isEditing: $isEditing
            )
            .foregroundStyle(isEditing ? Color.flInk : .clear)
            .onSubmit { isEditing = false }
            .onExitCommand { isEditing = false }
        }
        .font(.system(size: 20, weight: .semibold))
        .frame(width: 492)
        .frame(minHeight: 34)
        .contentShape(Rectangle())
        .onTapGesture { isEditing = true }
        .help(goal)
    }

    private var nameField: some View {
        TitleField(prompt: "New category", text: $newCategory, isEditing: $isNamingFocused)
            .font(FLTypography.body)
            .foregroundStyle(Color.flInk)
            .frame(width: 240, height: 24)
            .onAppear { isNamingFocused = true }
            .onSubmit { finishNaming(saves: true) }
            .onExitCommand { finishNaming(saves: false) }
            .onChange(of: isNamingFocused) { was, now in if was, !now { finishNaming(saves: true) } }
    }

    private func finishNaming(saves: Bool) {
        let name = newCategory
        newCategory = ""
        isNaming = false
        if saves { controller.updateTask { _ = $0.addCategory(name) } }
    }
}

/// The block's category. At rest it is one word; a click slides the others out
/// beside it, and choosing one folds them away again. Nothing opens over the
/// time, and nothing on the page moves.
private struct CategoryPicker: View {
    @Binding var isOpen: Bool
    let onNew: () -> Void
    @EnvironmentObject private var controller: MenuBarController
    @State private var hovered: Slot?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Slot: Hashable {
        case category(String)
        case new
    }

    private static let height: CGFloat = 26
    private static let gap: CGFloat = 2

    private var names: [String] { controller.config.task.categories }
    private var current: String { controller.config.task.category }

    var body: some View {
        let layout = self.layout
        let pill = isOpen ? layout.places[.category(current)] ?? .zero : .zero
        ZStack {
            Capsule()
                .fill(wash(current))
                .frame(width: width(.category(current)), height: Self.height)
                .offset(x: pill.x, y: pill.y)

            ForEach(names, id: \.self) { name in
                word(name, at: layout.places[.category(name)] ?? .zero)
            }

            let place = layout.places[.new] ?? .zero
            Button(action: onNew) {
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(hovered == .new ? Color.flInk : Color.flInkSoft)
                    .frame(width: width(.new), height: Self.height)
                    .background(Capsule().fill(hovered == .new ? Color.flSunken : .clear))
                    .contentShape(Capsule())
            }
            .buttonStyle(FLChipButtonStyle())
            .onHover { hover(.new, $0) }
            .help("New category")
            .accessibilityLabel("New category")
            .modifier(Folding(isShown: isOpen, place: isOpen ? place : folded(place), fade: fade))
        }
        .frame(height: 24)
        // Two lines fit in the gap above the time. Any more make room.
        .padding(.bottom, isOpen ? CGFloat(max(0, layout.lines - 2)) * Self.height : 0)
        .animation(reduceMotion ? nil : FLAnimation.move, value: isOpen)
        .animation(FLAnimation.quick, value: hovered)
        .background {
            if isOpen {
                Button("Close") { isOpen = false }
                    .keyboardShortcut(.cancelAction)
                    .opacity(0)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Category")
    }

    private func word(_ name: String, at place: CGPoint) -> some View {
        let isCurrent = name == current
        return Button { choose(name) } label: {
            Text(name)
                .font(FLTypography.body)
                .lineLimit(1)
                .foregroundStyle(Color.flCategoryInk(controller.config.task.position(ofCategory: name)))
                .frame(width: width(.category(name)), height: Self.height)
                .background(Capsule().fill(hovered == .category(name) && !isCurrent ? wash(name).opacity(0.6) : .clear))
                .contentShape(Capsule())
        }
        .buttonStyle(FLChipButtonStyle())
        .onHover { hover(.category(name), $0) }
        .help(isOpen ? "" : "Change the category")
        .accessibilityHint(isOpen ? "" : "Shows the other categories")
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
        .modifier(Folding(isShown: isOpen || isCurrent, place: isOpen ? place : isCurrent ? .zero : folded(place), fade: fade))
        .zIndex(isCurrent ? 1 : 0)
    }

    private func choose(_ name: String) {
        guard isOpen else {
            isOpen = true
            return
        }
        // The pill is on the word at the click, and rides back with it.
        controller.updateTask { $0.category = name }
        DispatchQueue.main.async { isOpen = false }
    }

    private func hover(_ slot: Slot, _ isInside: Bool) {
        if isInside { hovered = slot } else if hovered == slot { hovered = nil }
    }

    private func wash(_ name: String) -> Color {
        .flCategoryWash(controller.config.task.position(ofCategory: name))
    }

    // MARK: Places

    /// Most of the way there already: starting from one point, the words
    /// would pass over each other.
    private func folded(_ place: CGPoint) -> CGPoint { CGPoint(x: place.x * 0.72, y: place.y) }

    /// Out once the current word has made room, gone before it comes back.
    private var fade: Animation {
        isOpen ? .easeOut(duration: 0.18).delay(reduceMotion ? 0 : 0.09) : .easeOut(duration: 0.1)
    }

    private func width(_ slot: Slot) -> CGFloat {
        guard case .category(let name) = slot else { return Self.height }
        let text = (name as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 13)])
        return ceil(text.width) + 22
    }

    /// Each word's centre, measured from the middle of the first line.
    private var layout: (places: [Slot: CGPoint], lines: Int) {
        let slots = names.map(Slot.category) + [.new]
        func length(_ slots: [Slot]) -> CGFloat {
            slots.map(width).reduce(0, +) + CGFloat(max(0, slots.count - 1)) * Self.gap
        }
        // Two even lines rather than a long one and a short one.
        let total = length(slots)
        let limit = total <= 560 ? 560 : min(760, max(320, total / 2 + 40))

        var lines: [[Slot]] = [[]]
        for slot in slots {
            if !lines[lines.count - 1].isEmpty, length(lines[lines.count - 1] + [slot]) > limit { lines.append([]) }
            lines[lines.count - 1].append(slot)
        }

        // Up a little with a second line, to keep it off the digits.
        let lift: CGFloat = lines.count > 1 ? 5 : 0
        var places: [Slot: CGPoint] = [:]
        for (row, line) in lines.enumerated() {
            var x = -length(line) / 2
            for slot in line {
                places[slot] = CGPoint(x: x + width(slot) / 2, y: CGFloat(row) * Self.height - lift)
                x += width(slot) + Self.gap
            }
        }
        return (places, lines.count)
    }

    /// Out of sight is also out of reach, for the pointer, Tab and VoiceOver.
    private struct Folding: ViewModifier {
        let isShown: Bool
        let place: CGPoint
        let fade: Animation

        func body(content: Content) -> some View {
            content
                .offset(x: place.x, y: place.y)
                .animation(fade) { $0.opacity(isShown ? 1 : 0) }
                .disabled(!isShown)
                .allowsHitTesting(isShown)
                .accessibilityHidden(!isShown)
        }
    }
}

/// Text edited where it is read: no box, only a caret, so nothing on the page
/// moves or changes when you click into it.
private struct TitleField: View {
    let prompt: String
    @Binding var text: String
    var isEditing: FocusState<Bool>.Binding
    @State private var promptWidth: CGFloat = 0

    var body: some View {
        ZStack {
            if text.isEmpty {
                Text(prompt)
                    .foregroundStyle(Color.flInkSoft)
                    .onGeometryChange(for: CGFloat.self, of: \.size.width) { promptWidth = $0 }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            TextField(prompt, text: $text, prompt: Text(""), axis: .vertical)
                .lineLimit(1...2)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.center)
                .tint(Color.flAccentDeep)
                .focused(isEditing)
                // A centred field puts its caret in the middle of the prompt;
                // this puts it where the first letter goes.
                .offset(x: text.isEmpty ? -promptWidth / 2 - 1 : 0)
        }
    }
}

/// During a break the title is what to do with it.
private struct BreakTitle: View {
    @EnvironmentObject private var controller: MenuBarController

    var body: some View {
        VStack(spacing: 4) {
            Text(controller.breakSuggestion?.title ?? (controller.currentBreakIsLong ? "Long break" : "Break"))
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.flInk)
                .frame(minHeight: 28)
            if let suggestion = controller.breakSuggestion {
                Text(doneLine(suggestion.kind) ?? suggestion.detail)
                    .font(FLTypography.body)
                    .foregroundStyle(Color.flInkSoft)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 400)
            }
        }
        .padding(.bottom, 6)
    }

    /// Once it's done, how often you have, instead of how to.
    private func doneLine(_ kind: BreakSuggestionKind) -> String? {
        guard controller.breakPick?.done == true else { return nil }
        return BreakGuideView.tally(
            for: kind,
            today: controller.breakActivity.countToday(of: kind),
            week: controller.breakActivity.countThisWeek(of: kind)
        )
    }
}

// MARK: - Controls

/// One wide button between two round ones, each with its caption under it.
private struct BlockControls: View {
    /// The length being set, live while the ruler moves.
    let minutes: Int
    let isTyping: Bool
    @Binding var showsEscape: Bool
    @State private var showsCustomBreak = false
    @EnvironmentObject private var controller: MenuBarController

    private static let centreWidth: CGFloat = 208

    var body: some View {
        VStack(spacing: 4) {
            HStack(alignment: .top, spacing: 12) {
                switch controller.snapshot.phase {
                case .focus where controller.isStrictLocked:
                    extend
                    column(width: Self.centreWidth) {
                        Label("Strict until \(endLabel)", systemImage: "lock.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color.flInk)
                            .frame(height: 52)
                    } caption: { Text(restCaption) }
                    round("rectangle.portrait.and.arrow.right", "Emergency exit…") { showsEscape = true }

                case .focus:
                    extend
                    wide("End session", isPrimary: false) { controller.requestStopSession() } caption: { Text(restCaption) }
                    round("forward.end.fill", "Skip to break") { controller.requestSkipPhase() }

                case .break:
                    extend
                    wide("Start next block", isPrimary: false) { controller.requestSkipPhase() } caption: { Text("Break ends at \(endLabel)") }
                    round("stop.fill", "End session") { controller.requestStopSession() }

                default:
                    breakMenu
                    start
                    strict
                }
            }

            if controller.snapshot.phase == .breakEnded {
                HStack(spacing: 6) {
                    Button("+\(MenuBarController.extendMinutes) min break") { controller.extendCurrentPhase() }
                        .buttonStyle(FLActionButtonStyle(variant: .quiet, minHeight: 30))
                    Button("End cycle") { controller.requestStopSession() }
                        .buttonStyle(FLActionButtonStyle(variant: .quiet, minHeight: 30))
                }
            }
        }
    }

    // MARK: The three places

    private var start: some View {
        let isStrict = controller.nextBlockIsStrict
        return wide(isStrict ? "Start strict block" : "Start focus", isPrimary: true) {
            controller.startFocus()
        } caption: {
            // Counted from now, so it moves with the clock.
            TimelineView(.everyMinute) { _ in startCaption }
        }
        // A strict block never starts on a stray Return.
        .keyboardShortcut(isStrict || isTyping ? nil : .defaultAction)
    }

    @ViewBuilder
    private var startCaption: some View {
        let ends = MenuBarController.shortTime(Date().addingTimeInterval(TimeInterval(minutes * 60)))
        if controller.nextBlockIsStrict {
            Text("Can’t be ended until \(ends). The emergency exit waits \(Self.wait(controller.config.strict.escapeWaitSeconds)).")
                .foregroundStyle(Color.flInk)
        } else if let warning = controller.scheduleWarning {
            Text("\(warning.occurrence.schedule.name) starts at \(MenuBarController.shortTime(warning.startsAt))")
        } else if let heldUntil = controller.scheduleHeldUntil, let occurrence = controller.pendingScheduleOccurrence {
            Text("\(occurrence.schedule.name) starts at \(MenuBarController.shortTime(heldUntil))")
        } else if controller.snapshot.phase != .breakEnded, controller.isScheduleDoneForToday,
                  let occurrence = controller.activeScheduleOccurrence {
            Text("\(occurrence.schedule.name) is done for today")
        } else if let autopilot = controller.autoResumeStatusLine {
            Text(autopilot)
        } else {
            Text("Until \(ends)")
        }
    }

    private static func wait(_ seconds: Int) -> String {
        guard seconds >= 60 else { return "\(seconds) s" }
        let minutes = seconds / 60
        let remainder = seconds % 60
        return remainder == 0 ? "\(minutes) min" : "\(minutes) min \(remainder) s"
    }

    private var endLabel: String {
        controller.snapshot.phaseEndsAt.map(MenuBarController.shortTime) ?? "the end"
    }

    private var restCaption: String {
        let minutes = controller.snapshot.breakMinutes
        guard minutes > 0 else { return "Ends at \(endLabel)" }
        return "\(minutes) min \(controller.currentBreakIsLong ? "long break" : "break") at \(endLabel)"
    }

    private var extend: some View {
        round("plus", "\(MenuBarController.extendMinutes) more min") { controller.extendCurrentPhase() }
            .accessibilityLabel("Add \(MenuBarController.extendMinutes) minutes")
    }

    private var strict: some View {
        let isOn = controller.nextBlockIsStrict
        return round(isOn ? "lock.fill" : "lock.open", isOn ? "Strict" : "Not strict", isOn: isOn) {
            controller.nextBlockStrictChoice = !isOn
        }
        .disabled(controller.nextBlockStrictIsForced)
        .help(controller.nextBlockStrictIsForced
              ? "This block is strict because the run or schedule it belongs to is"
              : isOn ? "This block can’t be ended early. Click to make it a normal block."
                     : "Make this block strict: it can’t be ended early")
        .accessibilityLabel("Strict block")
        .accessibilityValue(isOn ? "On" : "Off")
        .accessibilityAddTraits(.isToggle)
    }

    private var breakMenu: some View {
        let current = controller.config.breakMinutes
        let choices = Set([0, 5, 10, 15, 20, 30, current]).sorted()
        return column(width: 108) {
            Menu {
                ForEach(choices, id: \.self) { choice in
                    Button { controller.updateBreakMinutes(choice) } label: {
                        let title = choice == 0 ? "No break" : "\(choice) min"
                        if choice == current { Label(title, systemImage: "checkmark") } else { Text(title) }
                    }
                }
                Divider()
                Button("Custom…") { showsCustomBreak = true }
            } label: {
                Image(systemName: "cup.and.saucer").modifier(RoundFace())
            }
            .menuStyle(.button)
            .buttonStyle(FLChipButtonStyle())
            .menuIndicator(.hidden)
            .fixedSize()
            .popover(isPresented: $showsCustomBreak, arrowEdge: .top) {
                FLDurationField(
                    label: "Break",
                    minutes: Binding(get: { controller.config.breakMinutes }, set: { controller.updateBreakMinutes($0) }),
                    range: 0...60
                )
                .padding(16)
            }
            // A schedule can start a block while it is open.
            .onDisappear { showsCustomBreak = false }
            .help("How long the break after this block is")
            .accessibilityLabel("Break after this block")
            .accessibilityValue(current == 0 ? "No break" : "\(current) minutes")
        } caption: {
            Text(current == 0 ? "No break" : "\(current) min break")
        }
    }

    // MARK: Shapes

    private func column<Control: View, Caption: View>(
        width: CGFloat,
        @ViewBuilder control: () -> Control,
        @ViewBuilder caption: () -> Caption
    ) -> some View {
        VStack(spacing: 8) {
            control()
            caption()
                .font(FLTypography.callout)
                .monospacedDigit()
                .foregroundStyle(Color.flInkSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                // Room for the strict line's second row, so nothing on the
                // page moves when Strict is switched on.
                .frame(minHeight: controller.isSessionActive ? nil : 30, alignment: .top)
        }
        .frame(width: width)
    }

    private func round(_ symbol: String, _ caption: String, isOn: Bool = false, action: @escaping () -> Void) -> some View {
        column(width: 108) {
            Button(action: action) {
                Image(systemName: symbol).modifier(RoundFace(isOn: isOn))
            }
            .buttonStyle(FLChipButtonStyle())
            .accessibilityLabel(caption)
        } caption: {
            Text(caption).accessibilityHidden(true)
        }
    }

    private func wide<Caption: View>(
        _ title: String, isPrimary: Bool, action: @escaping () -> Void,
        @ViewBuilder caption: () -> Caption
    ) -> some View {
        column(width: Self.centreWidth) {
            Button(action: action) { Text(title).font(.system(size: 16, weight: .semibold)) }
                .buttonStyle(FLActionButtonStyle(variant: isPrimary ? .primary : .secondary, minHeight: 52, fullWidth: true))
        } caption: { caption() }
    }
}

private struct RoundFace: ViewModifier {
    var isOn = false
    @State private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .font(.system(size: 17, weight: .medium))
            .contentTransition(reduceMotion ? .identity : .symbolEffect(.replace))
            .foregroundStyle(isOn ? Color.flAccentDeep : Color.flInk)
            .frame(width: 52, height: 52)
            .background(Circle().fill(isOn ? Color.flAccentSoft : Color.flSunken))
            .overlay(Circle().fill(isHovered ? Color.flSunken : .clear))
            .contentShape(Circle())
            .onHover { isHovered = $0 }
            .animation(FLAnimation.quick, value: isHovered)
    }
}

/// The two usual lengths, and any other focus length typed in. The break has
/// its own control, the cup.
private struct ExactLength: View {
    @EnvironmentObject private var controller: MenuBarController

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FLSegmentedControl(
                options: FocusPreset.allCases.filter { $0 != .custom },
                selection: Binding(get: { controller.preset }, set: { controller.selectPreset($0) }),
                title: \.title,
                accessibilityLabel: "Block length"
            )
            FLDurationField(
                label: "Focus",
                minutes: Binding(get: { controller.config.focusMinutes }, set: { controller.updateFocusMinutes($0) }),
                range: AppConfig.focusMinutesRange
            )
        }
        .padding(16)
    }
}

// MARK: - Check-in

/// One tap about the block that just ended; a note is optional and extra.
private struct CheckInRow: View {
    let entry: SessionHistoryEntry
    @EnvironmentObject private var controller: MenuBarController
    @State private var note = ""
    @State private var isWriting = false

    var body: some View {
        VStack(spacing: 10) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 14) { question.fixedSize(); answers }
                VStack(spacing: 8) { question; answers }
            }

            if isWriting, let outcome = entry.checkIn?.outcome {
                HStack(spacing: 8) {
                    TextField("A note for next time", text: $note, prompt: .flPrompt("A note for next time"))
                        .flField(width: 300)
                        .onChange(of: note) { _, value in note = String(value.prefix(500)) }
                        .onSubmit { save(outcome) }
                    Button("Save note") { save(outcome) }.buttonStyle(FLInlineButtonStyle())
                }
            }
        }
        .onAppear { note = entry.checkIn?.note ?? "" }
    }

    private var question: some View {
        let goal = entry.task?.goal ?? ""
        return Text(goal.isEmpty ? "How did that block go?" : "How did “\(goal)” go?")
            .font(FLTypography.body)
            .foregroundStyle(Color.flInk)
            .lineLimit(2)
            .multilineTextAlignment(.center)
    }

    private var answers: some View {
        HStack(spacing: 12) {
            FLSegmentedControl(
                options: CheckInOutcome.allCases.map { Optional($0) },
                selection: Binding(
                    get: { entry.checkIn?.outcome },
                    set: { if let outcome = $0 { controller.saveCheckIn(outcome: outcome, note: note) } }
                ),
                title: { $0?.title ?? "" },
                accessibilityLabel: "How the block went"
            )
            if entry.checkIn != nil, !isWriting {
                Button(note.isEmpty ? "Add a note" : "Edit note") { isWriting = true }
                    .buttonStyle(FLLinkButtonStyle())
            }
        }
        .fixedSize()
    }

    private func save(_ outcome: CheckInOutcome) {
        controller.saveCheckIn(outcome: outcome, note: note)
        isWriting = false
    }
}

// MARK: - Guard

/// What the block takes away, on one line at the foot of the page, where it
/// is never scrolled out of sight.
private struct GuardLine: View {
    @ObservedObject var permissions: PermissionCenter
    @EnvironmentObject private var controller: MenuBarController
    @State private var isHovered = false

    var body: some View {
        VStack(spacing: 6) {
            if let browser = controller.browserPermissionProblem, !controller.config.blockedSites.isEmpty {
                unguardedBrowserWarning(browser).frame(maxWidth: 420)
            }

            Button { controller.page = .blockedApps } label: {
                HStack(spacing: 10) {
                    if controller.activeBlockedApps.isEmpty {
                        Image(systemName: controller.activeBlockedSites.isEmpty ? "shield" : "globe")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.flInkSoft)
                    } else {
                        FLAppPile(apps: controller.activeBlockedApps.map { .init(id: $0.bundleId, bundleId: $0.bundleId) }, size: 22)
                    }
                    line
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Color.flInkSoft)
                }
                .font(FLTypography.body)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .frame(minHeight: 38)
                .background(Capsule().fill(isHovered ? Color.flSunken : .clear))
                .contentShape(Capsule())
            }
            .buttonStyle(FLChipButtonStyle())
            .onHover { isHovered = $0 }
            .animation(FLAnimation.quick, value: isHovered)
            .help("Change what is guarded")
        }
    }

    /// One run of text, so it wraps when it has to and is never cut.
    private var line: Text {
        let what = Text(summary).foregroundStyle(Color.flInk)
        guard let (promise, tint) = promise else { return what }
        return what + Text(". ").foregroundStyle(Color.flInk) + Text(promise + ".").foregroundStyle(tint)
    }

    private var promise: (String, Color)? {
        guard !isEmpty, !isOnBreak else { return nil }
        // The amber line above says it when one browser is the reason.
        if !controller.activeBlockedSites.isEmpty, allowed.isEmpty, controller.browserPermissionProblem == nil {
            return ("Websites wait for a browser’s OK", .flDanger)
        }
        let mode = controller.config.blockerMode
        if let caller = controller.activeBlockedApps.first(where: {
            $0.isCallingApp && $0.effectiveBehavior(default: mode) == .quitApp
        }) {
            return ("Opening \(caller.name) ends its calls", .flDanger)
        }
        switch mode {
        case .guardScreen: return ("Calls keep going", .flInkSoft)
        case .hideOnly: return ("Apps are hidden, not closed", .flInkSoft)
        case .quitApp: return ("Guarded apps close", .flInkSoft)
        }
    }

    private var isOnBreak: Bool { controller.snapshot.phase == .break }

    private var isEmpty: Bool { controller.activeBlockedApps.isEmpty && controller.activeBlockedSites.isEmpty }

    private var allowed: [SupportedBrowser] {
        permissions.installedBrowsers.filter {
            permissions.state(for: $0) == .granted && controller.browserPermissionProblem != $0
        }
    }

    /// "Guards 3 apps, and 3 websites in Safari only": where websites are
    /// guarded is part of what is guarded, so it is said in the same breath.
    /// Counts, not names: the icons beside this already say which apps.
    private var summary: String {
        let apps = controller.activeBlockedApps
        let sites = controller.activeBlockedSites.count
        guard !isEmpty else {
            return controller.config.blockedApps.isEmpty && controller.config.blockedSites.isEmpty
                ? "Nothing guarded yet. Choose apps and websites"
                : "Everything guarded is switched off"
        }
        if isOnBreak { return freedom(apps: apps.map(\.name), sites: sites) }

        let verb = controller.snapshot.phase == .focus ? "Guarding" : "Guards"
        let appWords = apps.isEmpty ? nil : apps.count == 1 ? apps[0].name : "\(apps.count) apps"
        guard sites > 0 else { return "\(verb) \(appWords ?? "")" }
        let siteWords = "\(sites) website\(sites == 1 ? "" : "s")"
        guard !allowed.isEmpty else {
            return "\(verb) " + [appWords, siteWords].compactMap { $0 }.joined(separator: " and ")
        }
        let browsers = allowed.map(\.displayName).formatted(.list(type: .and))
        return "\(verb) " + [appWords, "\(siteWords) in \(browsers) only"].compactMap { $0 }.joined(separator: ", and ")
    }

    /// "Discord and 2 sites are yours until 1:23 PM": what the break hands
    /// back, which is the moment someone on a call wants to know it.
    private func freedom(apps: [String], sites: Int) -> String {
        var things = Array(apps.prefix(2))
        if apps.count > 2 { things.append("\(apps.count - 2) more") }
        if sites > 0 { things.append("\(sites) site\(sites == 1 ? "" : "s")") }
        let list = things.count == 1 ? things[0] : things.dropLast().joined(separator: ", ") + " and " + things[things.count - 1]
        let isPlural = things.count > 1 || (apps.isEmpty && sites > 1)
        let until = controller.snapshot.phaseEndsAt.map { " until \(MenuBarController.shortTime($0))" } ?? ""
        return "\(list) \(isPlural ? "are" : "is") yours\(until)"
    }

    /// Without the browser's OK, Quietwhile can't see its tabs, so guarded
    /// sites open freely. That is said here, above everything else.
    private func unguardedBrowserWarning(_ browser: SupportedBrowser) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 11.5))
                .foregroundStyle(Color.flWarningInk)

            Text("Websites aren’t guarded in \(browser.displayName) yet")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.flInk)
                .fixedSize(horizontal: false, vertical: true)

            Button("Allow…") {
                controller.page = .blockedApps
            }
            .buttonStyle(FLLinkButtonStyle(tint: .flWarningInk))
        }
    }
}
