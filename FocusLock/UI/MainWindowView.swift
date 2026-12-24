import FocusLockCore
import SwiftUI

enum MainPage: String, CaseIterable, Identifiable {
    case focus
    case blockedApps
    case schedules
    case history
    case analytics
    case insights
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .focus:
            return "Focus"
        case .blockedApps:
            return "Blocked"
        case .schedules:
            return "Schedules"
        case .history:
            return "History"
        case .analytics:
            return "Analytics"
        case .insights:
            return "Insights"
        case .settings:
            return "Settings"
        }
    }

    var systemImage: String {
        switch self {
        case .focus:
            return "timer"
        case .blockedApps:
            return "shield"
        case .schedules:
            return "calendar.badge.clock"
        case .history:
            return "clock.arrow.circlepath"
        case .analytics:
            return "chart.bar.xaxis"
        case .insights:
            return "sparkle.magnifyingglass"
        case .settings:
            return "gearshape"
        }
    }
}

struct MainWindowView: View {
    @EnvironmentObject private var controller: MenuBarController

    var body: some View {
        Group {
            if controller.isOnboarding {
                OnboardingView()
                    .transition(.opacity)
            } else {
                mainLayout
                    .transition(.opacity)
            }
        }
        .animation(FLAnimation.standard, value: controller.isOnboarding)
        .frame(minWidth: 860, minHeight: 600)
    }

    private var mainLayout: some View {
        VStack(spacing: 0) {
            MainTopBar()

            Group {
                switch controller.page {
                case .focus:
                    FocusPageView()
                case .blockedApps:
                    BlockedAppsView()
                case .schedules:
                    SchedulesView()
                case .history:
                    SessionHistoryView()
                case .analytics:
                    AnalyticsView()
                case .insights:
                    InsightsView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .flScrollGutterHost()
        }
        // The top bar starts at the window's top edge, so the title shares
        // the titlebar with the traffic lights.
        .ignoresSafeArea(.container, edges: .top)
        // One canvas behind every page, as a Mac window has; the cards on it
        // carry the structure.
        .background(Color.flCanvas.ignoresSafeArea())
    }
}

extension MainPage {
    /// Every page with a place in the Window menu, in ⌘1–⌘6 order. Settings
    /// has ⌘, instead.
    static let tabs: [MainPage] = [.focus, .blockedApps, .schedules, .history, .analytics, .insights]

    /// The tab bar: four places. Analytics, Insights and History share one
    /// tab, Stats, and a switcher at the top of each.
    static let tabBar: [MainPage] = [.focus, .blockedApps, .schedules, .analytics]

    /// The three views of your focus that live under Stats.
    static let statsPages: [MainPage] = [.analytics, .insights, .history]

    var isStats: Bool {
        Self.statsPages.contains(self)
    }

    /// The tab this page sits under.
    var tab: MainPage {
        isStats ? .analytics : self
    }

    var tabTitle: String {
        self == .analytics ? "Stats" : title
    }

    var tabSymbol: String {
        switch self {
        case .focus:
            return "timer"
        case .blockedApps:
            return "shield.lefthalf.filled"
        case .schedules:
            return "calendar"
        case .analytics, .insights, .history:
            return "chart.bar.xaxis"
        case .settings:
            return "gearshape"
        }
    }
}

// MARK: - Top bar

/// The window's own title beside the traffic lights, as a titled Mac window
/// has, and under it a tab bar of four places, with where you stand (session
/// or streak) and Settings on the right.
private struct MainTopBar: View {
    @EnvironmentObject private var controller: MenuBarController
    @Namespace private var tabs
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Stats opens on whichever of its views you last had.
    @State private var lastStatsPage: MainPage = .analytics

    var body: some View {
        VStack(spacing: 0) {
            // The titlebar row. AppKit's own title is hidden, because it
            // would be centred over the tabs; this one sits where a unified
            // toolbar puts it.
            HStack {
                Text(AppIdentity.name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.flInk)
                    .accessibilityHidden(true)
                Spacer()
            }
            .padding(.leading, 80)
            .frame(height: 32)

            // Equal flexible sides keep the tabs centred and give the corner
            // only the room beside them, so the status shortens instead of
            // running under the tabs.
            HStack(spacing: 12) {
                Color.clear
                    .frame(maxWidth: .infinity, maxHeight: 1)

                tabBar
                    .fixedSize()

                HStack(spacing: 8) {
                    Spacer(minLength: 0)
                    statusPill
                    settingsButton
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 20)
            .frame(height: 46)
        }
        .onChange(of: controller.page) { _, page in
            if page.isStats { lastStatsPage = page }
        }
    }

    // MARK: Tabs

    private var tabBar: some View {
        HStack(spacing: 2) {
            ForEach(MainPage.tabBar) { page in
                tab(page)
            }
        }
        // One chip behind the tabs, moved to whichever is open.
        .background {
            if MainPage.tabBar.contains(controller.page.tab) {
                Capsule()
                    .fill(Color.flTabSelected)
                    .shadow(color: .black.opacity(0.12), radius: 3, y: 1)
                    .matchedGeometryEffect(id: controller.page.tab, in: tabs, isSource: false)
            }
        }
        .padding(3)
        .background(
            Capsule()
                .fill(Color.flSunken)
        )
        .onMoveCommand { direction in
            let pages = MainPage.tabBar
            guard let index = pages.firstIndex(of: controller.page.tab) else { return }
            switch direction {
            case .left where index > 0: select(pages[index - 1])
            case .right where index < pages.count - 1: select(pages[index + 1])
            default: break
            }
        }
        // One picker of pages for VoiceOver, "Focus, 1 of 4", not four buttons.
        .accessibilityRepresentation {
            Picker("Page", selection: Binding(get: { controller.page.tab }, set: { select($0) })) {
                ForEach(MainPage.tabBar) { page in
                    Text(page.tabTitle).tag(page)
                }
            }
            .pickerStyle(.segmented)
        }
        // The chip slides between tabs; with Reduce Motion it just moves.
        .animation(reduceMotion ? nil : FLAnimation.move, value: controller.page.tab)
    }

    private func select(_ page: MainPage) {
        if page == .analytics {
            if !controller.page.isStats { controller.page = lastStatsPage }
        } else {
            controller.page = page
        }
    }

    private func tab(_ page: MainPage) -> some View {
        let isSelected = controller.page.tab == page
        let needsAnswer = page == .blockedApps && controller.browserPermissionProblem != nil

        return Button {
            select(page)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: page.tabSymbol)
                    .font(.system(size: 12, weight: .semibold))
                    .frame(width: 16)
                Text(page.tabTitle)
                    .font(.system(size: 13, weight: .semibold))

                if needsAnswer {
                    Circle()
                        .fill(Color.flWarningInk)
                        .frame(width: 6, height: 6)
                        .accessibilityLabel("Needs your OK")
                }
            }
            .foregroundStyle(isSelected ? Color.flTabSelectedInk : Color.flInkSoft)
            .padding(.horizontal, 14)
            .frame(height: 30)
            .matchedGeometryEffect(id: page, in: tabs)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    // MARK: Corner

    /// Where you stand: the figure in the weight the eye lands on, the words
    /// around it secondary.
    private var statusPill: some View {
        Button {
            controller.page = .focus
        } label: {
            ViewThatFits(in: .horizontal) {
                statusLine(status.after)
                statusLine(status.afterShort)
                statusLine(status.afterTiny ?? status.afterShort)
            }
            .lineLimit(1)
            .padding(.horizontal, 10)
            .frame(height: 30)
            .background(Capsule().fill(isStatusHovered ? Color.flSunken : .clear))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { isStatusHovered = $0 }
        .animation(FLAnimation.quick, value: isStatusHovered)
        .help("Go to Focus")
        .accessibilityLabel([status.before, status.figure, status.after].compactMap { $0 }.joined(separator: " "))
    }

    @State private var isStatusHovered = false
    @State private var isSettingsHovered = false

    private func statusLine(_ after: String?) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            if let before = status.before {
                Text(before)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(status.tint)
            }
            if let figure = status.figure {
                Text(figure)
                    .font(.system(size: 13, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Color.flInk)
            }
            if let after {
                Text(after)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.flInkSoft)
            }
        }
    }

    private struct Status {
        var before: String?
        var figure: String?
        var after: String?
        var afterShort: String?
        /// For the narrowest window, where even the short form would be cut.
        var afterTiny: String?
        var tint: Color = .flInkSoft
    }

    private var status: Status {
        let countdown = controller.displayCountdown

        switch controller.snapshot.phase {
        case .focus:
            let label = controller.snapshot.isStrict ? "Strict" : "Guarding"
            return Status(before: label, figure: countdown, tint: .flAccentDeep)
        case .break:
            return Status(before: "Break", figure: countdown, tint: .flRest)
        case .breakEnded:
            return Status(before: "Break done", tint: .flRest)
        default:
            let streak = controller.streak
            let minutes = controller.sessionStats.focusMinutesToday
            guard streak > 0 else {
                // Someone coming back gets something to pick up from, not a
                // verdict on the days they missed.
                guard let last = controller.lastActiveDay else {
                    return Status(after: "No streak yet", afterShort: "No streak yet")
                }
                let day = Self.dayLabel(last.date)
                return Status(
                    after: "Last focus \(day) · \(RunRecap.duration(last.minutes))",
                    afterShort: "Last focus \(day)",
                    afterTiny: day
                )
            }
            let days = "day streak"
            let today = minutes > 0 ? "\(days) · \(RunRecap.duration(minutes)) today" : days
            return Status(figure: "\(streak)", after: today, afterShort: days, afterTiny: streak == 1 ? "day" : "days")
        }
    }

    /// "Fri" within the last week, "Sep 28" before that.
    private static func dayLabel(_ date: Date) -> String {
        let calendar = Calendar.current
        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: Date())
        ).day ?? 0
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate(days < 7 ? "EEE" : "MMM d")
        return formatter.string(from: date)
    }

    private var settingsButton: some View {
        let isSelected = controller.page == .settings

        return Button {
            controller.page = .settings
        } label: {
            Image(systemName: "gearshape")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(isSelected || isSettingsHovered ? Color.flTabSelectedInk : Color.flInkSoft)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(isSelected ? Color.flTabSelected : Color.flSunken)
                        .shadow(color: .black.opacity(isSelected ? 0.12 : 0), radius: 3, y: 1)
                )
                // 40px to click; the status beside it stops 8px short.
                .flReach(4)
        }
        .buttonStyle(FLChipButtonStyle())
        .flReachCancelled(4)
        .onHover { isSettingsHovered = $0 }
        .animation(FLAnimation.quick, value: isSettingsHovered)
        .help("Settings (⌘,)")
        .accessibilityLabel("Settings")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

/// The header the three Stats pages share: the title, a switcher between
/// Analytics, Insights and History, and the open page's own controls.
struct StatsHeader<Trailing: View>: View {
    @EnvironmentObject private var controller: MenuBarController
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .bottom, spacing: FLSpacing.md) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Stats")
                    .font(FLTypography.largeTitle)
                    .foregroundStyle(Color.flInk)
                    .accessibilityAddTraits(.isHeader)

                FLSegmentedControl(
                    options: MainPage.statsPages,
                    selection: Binding(get: { controller.page }, set: { controller.page = $0 }),
                    title: \.title,
                    accessibilityLabel: "Stats view"
                )
            }

            Spacer(minLength: FLSpacing.md)

            trailing()
        }
        .padding(.horizontal, FLLayout.pageInset)
        .padding(.top, 14)
        .padding(.bottom, 18)
        .flPinnedInset()
    }
}
