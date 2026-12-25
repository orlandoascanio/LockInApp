import FocusLockCore
import SwiftUI

struct SessionHistoryView: View {
    @EnvironmentObject private var controller: MenuBarController
    @State private var selectedCategory = ""

    private var stats: SessionStats {
        selectedCategory.isEmpty ? controller.sessionStats : SessionStats.make(from: filteredHistory)
    }

    /// Entries with no category — including everything recorded before
    /// categories existed — collect under one name rather than an empty label.
    private func categoryName(for entry: SessionHistoryEntry) -> String {
        let name = entry.task?.category ?? ""
        return name.isEmpty ? "Uncategorized" : name
    }

    private var categories: [String] {
        Array(Set(controller.history.map(categoryName))).sorted()
    }

    private var filteredHistory: [SessionHistoryEntry] {
        guard !selectedCategory.isEmpty else {
            return controller.history
        }
        return controller.history.filter { categoryName(for: $0) == selectedCategory }
    }

    /// One day's blocks, newest first, under one heading, so a date is read
    /// once and not on every row.
    private struct Day: Identifiable {
        let id: Date
        var entries: [SessionHistoryEntry]

        /// Completed blocks only, as every other total on the page counts.
        var minutes: Int {
            entries.filter { $0.status == .completed }.reduce(0) { $0 + $1.focusMinutes }
        }
    }

    private func days(in entries: [SessionHistoryEntry]) -> [Day] {
        let calendar = Calendar.current
        var days: [Day] = []
        for entry in entries {
            let start = calendar.startOfDay(for: entry.startedAt)
            if days.last?.id == start {
                days[days.count - 1].entries.append(entry)
            } else {
                days.append(Day(id: start, entries: [entry]))
            }
        }
        return days
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StatsHeader {
                ExportView()
            }

            if controller.history.isEmpty {
                FLEmptyState(
                    systemImage: "clock",
                    title: "No sessions yet",
                    detail: "Finish a focus block and it will be recorded here."
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    FLRule()
                    summaryRow
                        .flBand(vertical: 18)
                        .flPinnedInset()
                    FLRule()

                    HStack(spacing: 10) {
                        FLMenuPicker(
                            options: [""] + categories,
                            selection: selectedCategory,
                            title: { $0.isEmpty ? "All categories" : $0 },
                            onSelect: { selectedCategory = $0 },
                            width: 200,
                            accessibilityLabel: "Category"
                        )
                        Spacer()
                        Text(countLine)
                            .font(FLTypography.callout)
                            .foregroundStyle(Color.flInkSoft)
                    }
                    .padding(.horizontal, FLLayout.pageInset)
                    .padding(.top, 14)
                    .padding(.bottom, 14)
                    .flPinnedInset()

                    columnHeaders
                    rows
                }
            }

            if let message = controller.exportMessage {
                Text(message)
                    .font(FLTypography.caption)
                    .foregroundStyle(Color.flInkSoft)
                    .padding(.horizontal, FLLayout.pageInset)
                    .padding(.bottom, 12)
            }
        }
    }

    private var countLine: String {
        let count = filteredHistory.count
        let noun = "\(count) session\(count == 1 ? "" : "s")"
        return selectedCategory.isEmpty ? "\(noun) recorded" : "\(noun) in \(selectedCategory)"
    }

    private var summaryRow: some View {
        HStack(spacing: 20) {
            // Nothing yet today: lead with the last day there was something,
            // so coming back opens on what you did rather than four zeros.
            if let last = resumeDay {
                let day = Self.weekday(last.date)
                summaryItem(formatted(minutes: last.minutes), "focused \(day)")
                FLColumnRule()
                summaryItem("\(last.sessions)", last.sessions == 1 ? "session \(day)" : "sessions \(day)")
            } else {
                summaryItem(formatted(minutes: stats.focusMinutesToday), "focused today")
                FLColumnRule()
                summaryItem("\(stats.sessionsCompletedToday)", "sessions today")
            }
            FLColumnRule()
            if selectedCategory.isEmpty {
                summaryItem(formatted(minutes: controller.recentSummary.totalMinutes), "last 7 days")
                if controller.streak > 0 {
                    FLColumnRule()
                    summaryItem("\(controller.streak)", "day streak")
                }
            } else {
                summaryItem(formatted(minutes: stats.focusMinutesThisWeek), "this week")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// The last day with focus, when today has none and no category is
    /// narrowing the view.
    private var resumeDay: DailyFocus? {
        guard selectedCategory.isEmpty, stats.focusMinutesToday == 0,
              let last = controller.lastActiveDay, !last.isToday else { return nil }
        return last
    }

    /// "Fri" within the week, "Sep 28" before it.
    private static func weekday(_ date: Date) -> String {
        let calendar = Calendar.current
        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: Date())
        ).day ?? 0
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate(days < 7 ? "EEE" : "MMM d")
        return formatter.string(from: date)
    }

    private func summaryItem(_ value: String, _ label: String) -> some View {
        FLFigure(label: label.prefix(1).uppercased() + label.dropFirst(), value: value)
    }

    private var columnHeaders: some View {
        HStack(spacing: HistoryTableLayout.columnSpacing) {
            FLColumnLabel(text: "Started")
                .frame(width: HistoryTableLayout.timeWidth, alignment: .leading)

            FLColumnLabel(text: "Block")
                .frame(maxWidth: .infinity, alignment: .leading)

            FLColumnLabel(text: "Focus")
                .frame(width: HistoryTableLayout.focusWidth, alignment: .leading)

            FLColumnLabel(text: "Outcome")
                .frame(width: HistoryTableLayout.outcomeWidth, alignment: .leading)

            FLColumnLabel(text: "Guarded")
                .frame(width: HistoryTableLayout.guardedWidth, alignment: .trailing)
        }
        .padding(.horizontal, FLLayout.pageInset)
        .padding(.bottom, 8)
        .overlay(alignment: .bottom) {
            FLRule().padding(.horizontal, FLLayout.pageInset)
        }
        .flPinnedInset()
    }

    private var rows: some View {
        let entries = filteredHistory
        let peak = max(entries.map(\.focusMinutes).max() ?? 1, 1)

        return FLScrollView {
            LazyVStack(spacing: 0, pinnedViews: .sectionHeaders) {
                ForEach(days(in: entries)) { day in
                    Section {
                        ForEach(day.entries) { entry in
                            HistoryRow(
                                entry: entry,
                                peakMinutes: peak,
                                categoryInk: .flCategoryInk(controller.config.task.position(ofCategory: entry.task?.category ?? ""))
                            )
                            if entry.id != day.entries.last?.id {
                                FLRowDivider(inset: FLLayout.pageInset)
                            }
                        }
                    } header: {
                        dayHeader(day)
                    }
                }
            }
            .padding(.bottom, 22)
        }
        .flScrollEdges(top: 0)
    }

    private func dayHeader(_ day: Day) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(HistoryRow.dayTitle(for: day.id))
                .font(FLTypography.headline)
                .foregroundStyle(Color.flInk)
            Spacer()
            Text(day.minutes > 0 ? formatted(minutes: day.minutes) : "—")
                .font(FLTypography.callout)
                .monospacedDigit()
                .foregroundStyle(Color.flInkSoft)
                .accessibilityLabel(day.minutes > 0 ? "\(formatted(minutes: day.minutes)) focused" : "No finished blocks")
        }
        .padding(.horizontal, FLLayout.pageInset)
        .padding(.top, 14)
        .padding(.bottom, 8)
        // Opaque, so rows pass under the day while it holds at the top.
        .background(Color.flCanvas)
        .overlay(alignment: .bottom) {
            FLRowDivider(inset: FLLayout.pageInset)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func formatted(minutes: Int) -> String {
        guard minutes >= 60 else {
            return "\(minutes)m"
        }
        let hours = minutes / 60
        let remainder = minutes % 60
        return remainder == 0 ? "\(hours)h" : "\(hours)h \(remainder)m"
    }
}

private enum HistoryTableLayout {
    static let columnSpacing: CGFloat = 16
    /// "12:30 PM", in tabular figures.
    static let timeWidth: CGFloat = 66
    static let focusWidth: CGFloat = 116
    static let outcomeWidth: CGFloat = 112
    static let guardedWidth: CGFloat = 74
}

private struct HistoryRow: View {
    let entry: SessionHistoryEntry
    let peakMinutes: Int
    let categoryInk: Color
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: HistoryTableLayout.columnSpacing) {
            Text(MenuBarController.shortTime(entry.startedAt))
                .font(.system(size: 12))
                .monospacedDigit()
                .foregroundStyle(Color.flInkSoft)
                .frame(width: HistoryTableLayout.timeWidth, alignment: .leading)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(title)
                        .font(FLTypography.body)
                        .foregroundStyle(isNamedByCategory ? categoryInk : Color.flInk)
                        .lineLimit(1)
                    if entry.strictMode {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 9.5))
                            .foregroundStyle(Color.flInkSoft)
                            .help("Strict block")
                            .accessibilityLabel("Strict")
                    }
                }
                if let detail {
                    detail
                        .font(FLTypography.caption)
                        .lineLimit(1)
                }
            }
            // A long goal or note is cut in the row and whole here.
            .help([entry.task?.goal, entry.checkIn?.note].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: "\n"))
            .frame(maxWidth: .infinity, alignment: .leading)

            // The bar makes long and short blocks comparable at a glance,
            // without a second chart.
            HStack(spacing: 8) {
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.flSunken)

                    Capsule()
                        .fill(tint)
                        .frame(width: barWidth)
                }
                .frame(width: 44, height: 6)

                Text(minutesLabel)
                    .font(.system(size: 12.5, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(Color.flInk)
            }
            .frame(width: HistoryTableLayout.focusWidth, alignment: .leading)

            HStack(spacing: 7) {
                Circle()
                    .fill(tint)
                    .frame(width: 6, height: 6)

                Text(entry.status.displayName)
                    .font(.system(size: 12.5))
                    .foregroundStyle(Color.flInk)
            }
            .frame(width: HistoryTableLayout.outcomeWidth, alignment: .leading)

            // Apps and websites together, as the block counted them.
            Text(entry.blockedAppsCount > 0 ? "\(entry.blockedAppsCount)" : "—")
                .font(.system(size: 12.5))
                .monospacedDigit()
                .foregroundStyle(Color.flInkSoft)
                .help("Apps and websites guarded during this block")
                .accessibilityLabel("\(entry.blockedAppsCount) guarded")
                .frame(width: HistoryTableLayout.guardedWidth, alignment: .trailing)
        }
        .padding(.horizontal, FLLayout.pageInset)
        .padding(.vertical, 8)
        .frame(minHeight: 48)
        .background(isHovered ? Color.flSunken : .clear)
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .accessibilityElement(children: .combine)
    }

    private var title: String {
        let goal = entry.task?.goal ?? ""
        let category = entry.task?.category ?? ""
        if !goal.isEmpty { return goal }
        return category.isEmpty ? "Focus block" : category
    }

    private var isNamedByCategory: Bool {
        entry.task.map { $0.goal.isEmpty && !$0.category.isEmpty } ?? false
    }

    /// "Study · Goal done · the note", as much of it as there is. The
    /// category goes up to the title when there is no goal.
    private var detail: Text? {
        var parts: [Text] = []
        if let task = entry.task, !task.goal.isEmpty, !task.category.isEmpty {
            parts.append(Text(task.category).foregroundStyle(categoryInk))
        }
        if let checkIn = entry.checkIn {
            parts.append(Text(checkIn.outcome.title).foregroundStyle(checkIn.outcome.tint))
            if !checkIn.note.isEmpty {
                parts.append(Text(checkIn.note).foregroundStyle(Color.flInkSoft))
            }
        }
        guard let first = parts.first else { return nil }
        let dot = Text(" · ").foregroundStyle(Color.flInkSoft)
        return parts.dropFirst().reduce(first) { $0 + dot + $1 }
    }

    /// "25m", or "8 of 25m" for a block that ended early.
    private var minutesLabel: String {
        entry.status == .completed ? "\(entry.focusMinutes)m" : "\(entry.workedMinutes) of \(entry.focusMinutes)m"
    }

    private var barWidth: CGFloat {
        let ratio = CGFloat(entry.workedMinutes) / CGFloat(peakMinutes)
        return max(4, 44 * ratio)
    }

    private var tint: Color {
        switch entry.status {
        case .completed:
            return .flAccent
        case .cancelled:
            return .flInkSoft
        case .abandoned:
            return .flDanger
        }
    }

    static func dayTitle(for date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Today" }
        if calendar.isDateInYesterday(date) { return "Yesterday" }
        // The year only once it stops being this one.
        let formatter = calendar.isDate(date, equalTo: Date(), toGranularity: .year) ? dayFormatter : dateFormatter
        return formatter.string(from: date)
    }

    /// "Thu, Dec 17", as Analytics writes a day.
    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("EEE, MMM d")
        return formatter
    }()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}
