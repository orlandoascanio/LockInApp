import FocusLockCore
import SwiftUI

struct SchedulesView: View {
    @EnvironmentObject private var controller: MenuBarController

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FLPageHeader(title: "Schedules", subtitle: subtitle) {
                Button {
                    controller.addSchedule()
                } label: {
                    Label("Add schedule", systemImage: "plus")
                }
                .buttonStyle(FLActionButtonStyle(variant: .primary, minHeight: 34))
            }

            if controller.config.schedules.isEmpty {
                starters
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                FLScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if !controller.launchAtLogin {
                            loginHint
                                .padding(.horizontal, FLLayout.pageInset)
                                .padding(.bottom, 16)
                        }

                        ForEach(controller.config.schedules) { schedule in
                            FLRule()
                            ScheduleRow(schedule: schedule)
                                .flBand(vertical: 18)
                        }

                        FLRule()

                        Text("You get a minute’s warning before the first block, to put it off or skip it. After that, each break leads straight into the next block. When you stop, choose to resume in 30 minutes or be done for today. A block still running at the end time gets to finish. Strict means its focus blocks can’t be ended, skipped or quit.")
                            .font(FLTypography.caption)
                            .foregroundStyle(Color.flInkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                            .flBand(vertical: 14)
                    }
                }
                .flScrollEdges(top: 0)
            }
        }
    }

    private var subtitle: String {
        if let active = controller.activeScheduleOccurrence {
            if controller.scheduleWaitsForEdits {
                return "\(active.schedule.name) gives its warning a minute after your last change"
            }
            if controller.isScheduleDoneForToday {
                return "\(active.schedule.name) is done for today"
            }
            if let heldUntil = controller.scheduleHeldUntil {
                return "\(active.schedule.name) is paused until \(MenuBarController.shortTime(heldUntil))"
            }
            return "\(active.schedule.name) is on until \(MenuBarController.shortTime(active.end))"
        }
        if let next = controller.nextScheduleOccurrence {
            let calendar = Calendar.current
            let day = calendar.isDateInToday(next.start) ? "today"
                : calendar.isDateInTomorrow(next.start) ? "tomorrow"
                : next.start.formatted(.dateTime.weekday(.wide))
            return "Next: \(next.schedule.name), \(day) at \(MenuBarController.shortTime(next.start))"
        }
        return "Focus that starts itself"
    }

    /// Nothing here yet: a few schedules to start from, each one click.
    private var starters: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Start with one of these")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.flInk)
                .padding(.bottom, 14)

            FLRule()
            ForEach(ScheduleStarter.all) { starter in
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(starter.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.flInk)
                        Text("\(starter.days), \(Self.clock(starter.startMinute)) to \(Self.clock(starter.endMinute))")
                            .font(FLTypography.callout)
                            .monospacedDigit()
                            .foregroundStyle(Color.flInkSoft)
                    }
                    Spacer()
                    Button("Add") { controller.addSchedule(starter) }
                        .buttonStyle(FLActionButtonStyle(variant: .secondary, minHeight: 30))
                        .accessibilityLabel("Add \(starter.name)")
                }
                .padding(.vertical, 12)
                FLRule()
            }

            Text("You can change the days and times. You always get a minute’s warning before focus starts.")
                .font(FLTypography.caption)
                .foregroundStyle(Color.flInkSoft)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
        .frame(width: 460)
    }

    /// Minutes after midnight in this Mac's own time format.
    private static func clock(_ minute: Int) -> String {
        let day = Calendar.current.startOfDay(for: Date())
        let date = Calendar.current.date(bySettingHour: minute / 60, minute: minute % 60, second: 0, of: day) ?? day
        return MenuBarController.shortTime(date)
    }

    private var loginHint: some View {
        FLCallout(tone: .warning, systemImage: "power", title: "Schedules only run while Quietwhile is open.") {
            Button("Open Quietwhile at login") {
                controller.setLaunchAtLogin(true)
            }
            .buttonStyle(FLLinkButtonStyle(tint: .flWarningInk))
        }
    }
}

private struct ScheduleRow: View {
    @EnvironmentObject private var controller: MenuBarController
    let schedule: FocusSchedule

    /// From the first day of the week as set for this Mac.
    private static var weekdayOrder: [Int] {
        (0..<7).map { (Calendar.current.firstWeekday - 1 + $0) % 7 + 1 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                TextField("Name", text: binding(\.name), prompt: .flPrompt("Name"))
                    .font(.system(size: 15, weight: .semibold))
                    .flField(width: 220)

                FLStrictChip(isOn: schedule.strict, accessibilityLabel: "Strict blocks for \(schedule.name)") {
                    binding(\.strict).wrappedValue.toggle()
                }
                .help(schedule.strict
                      ? "This schedule’s focus blocks can’t be ended early. Click to make them normal blocks."
                      : "Make this schedule’s focus blocks strict: they can’t be ended early")

                if controller.activeScheduleOccurrence?.schedule.id == schedule.id {
                    if controller.isScheduleDoneForToday || controller.scheduleHeldUntil != nil {
                        FLBadge(text: controller.scheduleHeldUntil.map {
                            "Paused until \(MenuBarController.shortTime($0))"
                        } ?? "Done for today")
                        if !controller.isSessionActive {
                            Button("Resume") { controller.resumeSchedule() }
                                .buttonStyle(FLLinkButtonStyle())
                                .help("Start again after a minute’s warning")
                        }
                    } else {
                        FLBadge(text: "On now")
                    }
                }

                Spacer()

                FLRemoveButton(systemImage: "trash", label: "Delete \(schedule.name)") {
                    controller.requestRemoveSchedule(schedule)
                }

                FLSwitch(isOn: binding(\.isEnabled), label: "Enable \(schedule.name)")
            }

            // The days and the hours are one sentence, so one line while the
            // window has room for it.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: FLSpacing.lg) {
                    days
                    hours
                }
                VStack(alignment: .leading, spacing: 12) {
                    days
                    hours
                }
            }
            // Only the plan fades when it's off; its switch stays plain to
            // see, being the way back on.
            .opacity(schedule.isEnabled ? 1 : 0.55)
        }
        .animation(FLAnimation.quick, value: schedule.isEnabled)
    }

    private var days: some View {
        HStack(spacing: 6) {
            ForEach(Self.weekdayOrder, id: \.self) { weekday in
                dayChip(weekday)
            }
        }
    }

    private var hours: some View {
        HStack(spacing: 10) {
            FLTimePicker(label: "From", minute: binding(\.startMinute), showsLabel: false)
            Text("to")
                .font(FLTypography.body)
                .foregroundStyle(Color.flInkSoft)
                .accessibilityHidden(true)
            FLTimePicker(label: "To", minute: binding(\.endMinute), showsLabel: false)
            Text(durationLabel)
                .font(FLTypography.callout)
                .monospacedDigit()
                .foregroundStyle(Color.flInkSoft)
                .fixedSize()
        }
    }

    private var durationLabel: String {
        let minutes = schedule.durationMinutes
        let overnight = schedule.endMinute < schedule.startMinute ? " · ends next day" : ""
        return RunRecap.duration(minutes) + overnight
    }

    private func dayChip(_ weekday: Int) -> some View {
        let isOn = schedule.weekdays.contains(weekday)
        let symbol = Calendar.current.shortWeekdaySymbols[weekday - 1]
        return Button {
            var updated = schedule
            if isOn {
                updated.weekdays.remove(weekday)
            } else {
                updated.weekdays.insert(weekday)
            }
            controller.updateSchedule(updated)
        } label: {
            Text(symbol)
                .font(.system(size: 12, weight: isOn ? .semibold : .medium))
                .foregroundStyle(isOn ? Color.flOnAccent : Color.flInkSoft)
                .frame(width: 44, height: 26)
                .background(Capsule().fill(isOn ? Color.flAccentDeep : Color.flSunken))
                // To the middle of the gaps either side, and taller.
                .flReach(3)
        }
        .buttonStyle(FLChipButtonStyle())
        .flReachCancelled(3)
        .animation(FLAnimation.quick, value: isOn)
        .accessibilityLabel(Calendar.current.weekdaySymbols[weekday - 1])
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }

    private func binding<Value>(_ keyPath: WritableKeyPath<FocusSchedule, Value>) -> Binding<Value> {
        Binding(
            get: { schedule[keyPath: keyPath] },
            set: { value in
                var updated = schedule
                updated[keyPath: keyPath] = value
                controller.updateSchedule(updated)
            }
        )
    }
}
