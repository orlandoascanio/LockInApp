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
                FLEmptyState(
                    systemImage: "calendar.badge.clock",
                    title: "No schedules",
                    detail: "Add one and Quietwhile starts focus on its own — say, weekdays from 9:00 to 12:00 — and keeps the blocks rolling until the window closes."
                )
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

                        Text("Inside a window, each break rolls straight into the next block. Stopping a session skips the rest of that window; the next one starts as normal. A block still running when the window closes gets to finish. Strict means its focus blocks can’t be ended, skipped or quit.")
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
                return "\(active.schedule.name) starts a minute after your last change"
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
                    FLBadge(text: "On now")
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
