import AppKit
import FocusLockCore
import SwiftUI

/// What is held back during focus: apps, then websites, in one list. Each row
/// says in a sentence what happens when you reach for it, and opens in place
/// to change that.
struct BlockedAppsView: View {
    @EnvironmentObject private var controller: MenuBarController
    @State private var filter = ""
    /// The one row showing its options.
    @State private var openRow: String?
    @Environment(\.flScrollGutter) private var scrollGutter
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The same readable column as Settings.
    private static let columnWidth: CGFloat = 660

    /// A list you can take in at a glance needs no filter over it.
    private static let filterThreshold = 8

    private var query: String { filter.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var apps: [BlockedApp] {
        guard !query.isEmpty else { return controller.config.blockedApps }
        return controller.config.blockedApps.filter {
            $0.name.localizedCaseInsensitiveContains(query) || $0.bundleId.localizedCaseInsensitiveContains(query)
        }
    }

    private var sites: [BlockedSite] {
        guard !query.isEmpty else { return controller.config.blockedSites }
        return controller.config.blockedSites.filter { $0.pattern.localizedCaseInsensitiveContains(query) }
    }

    private var showsFilter: Bool {
        controller.config.blockedApps.count + controller.config.blockedSites.count > Self.filterThreshold || !filter.isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            if !query.isEmpty, apps.isEmpty, sites.isEmpty {
                noMatches
            } else {
                ScrollViewReader { scroller in
                    FLScrollView {
                        VStack(alignment: .leading, spacing: 28) {
                            if query.isEmpty || !apps.isEmpty { appsSection }
                            if query.isEmpty || !sites.isEmpty {
                                BlockedSitesSection(sites: sites, isFiltering: !query.isEmpty, openRow: $openRow)
                                    .id(Self.websites)
                            }
                        }
                        .animation(reduceMotion ? nil : FLAnimation.move, value: openRow)
                        .animation(reduceMotion ? nil : FLAnimation.move, value: controller.config.blockedApps.map(\.id))
                        .animation(reduceMotion ? nil : FLAnimation.move, value: controller.config.blockedSites.map(\.id))
                        .frame(maxWidth: Self.columnWidth, alignment: .leading)
                        .padding(.horizontal, FLLayout.pageInset)
                        .padding(.top, 8)
                        .padding(.bottom, FLLayout.pageInset)
                        .frame(maxWidth: .infinity)
                        // Centred in the window, not in what the scroll bar
                        // leaves, so it stays under the title.
                        .padding(.leading, scrollGutter)
                    }
                    .flScrollEdges(top: 0)
                    .onAppear {
                        // Arriving with a browser still unguarded means
                        // arriving to fix it.
                        if controller.browserPermissionProblem != nil {
                            scroller.scrollTo(Self.websites, anchor: .top)
                        }
                    }
                }
            }

            FLStatusMessage()
                .frame(maxWidth: Self.columnWidth, alignment: .leading)
                .padding(.horizontal, FLLayout.pageInset)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
        }
        .animation(FLAnimation.quick, value: controller.settingsMessage)
    }

    private static let websites = "websites"

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .bottom, spacing: FLSpacing.md) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Blocked")
                        .font(FLTypography.largeTitle)
                        .foregroundStyle(Color.flInk)
                        .accessibilityAddTraits(.isHeader)
                    Text(subtitle)
                        .font(FLTypography.callout)
                        .foregroundStyle(Color.flInkSoft)
                }
                Spacer(minLength: 0)
                if controller.isStrictLocked {
                    Label("Strict block: you can add, not remove", systemImage: "lock.fill")
                        .font(FLTypography.callout)
                        .foregroundStyle(Color.flInkSoft)
                }
            }
            if showsFilter { searchField }
        }
        .frame(maxWidth: Self.columnWidth, alignment: .leading)
        .padding(.horizontal, FLLayout.pageInset)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity)
    }

    /// "1 app and 2 websites held back while you focus".
    private var subtitle: String {
        let apps = controller.activeBlockedApps.count
        let sites = controller.activeBlockedSites.count
        let parts = [
            apps > 0 ? "\(apps) app\(apps == 1 ? "" : "s")" : nil,
            sites > 0 ? "\(sites) website\(sites == 1 ? "" : "s")" : nil,
        ].compactMap { $0 }
        guard parts.isEmpty else { return parts.joined(separator: " and ") + " held back while you focus" }
        return controller.config.blockedApps.isEmpty && controller.config.blockedSites.isEmpty
            ? "Nothing is held back yet"
            : "Everything here is switched off"
    }

    @FocusState private var filterFocused: Bool

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 11.5))
                .foregroundStyle(Color.flInkSoft)

            TextField("Filter", text: $filter, prompt: .flPrompt("Filter apps and websites"))
                .textFieldStyle(.plain)
                .font(FLTypography.body)
                .foregroundStyle(Color.flInk)
                .focused($filterFocused)
                .onExitCommand { filter = "" }

            if !filter.isEmpty {
                Button {
                    filter = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.flInkSoft)
                        .frame(width: 24, height: 30)
                        .contentShape(Rectangle())
                }
                .buttonStyle(FLChipButtonStyle())
                .accessibilityLabel("Clear filter")
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 30)
        .background(Color.flSunken, in: RoundedRectangle(cornerRadius: FLRadius.md, style: .continuous))
        .overlay(
            // The same violet ring as every other field, not the Mac's accent.
            RoundedRectangle(cornerRadius: FLRadius.md, style: .continuous)
                .strokeBorder(filterFocused ? Color.flAccentDeep : .clear, lineWidth: 1.5)
        )
        .animation(.easeOut(duration: 0.12), value: filterFocused)
    }

    private var noMatches: some View {
        VStack(spacing: FLSpacing.md) {
            FLEmptyState(
                systemImage: "magnifyingglass",
                title: "Nothing here matches “\(filter)”",
                detail: "Try another name, or add it if it isn’t on the list yet."
            )
            Button("Clear filter") { filter = "" }
                .buttonStyle(FLActionButtonStyle(variant: .secondary, minHeight: 32))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: Apps

    private var appsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            GuardedHeading(title: "Apps") {
                if !controller.config.blockedApps.isEmpty {
                    Button { controller.addBlockedAppFromPanel() } label: { Label("Add apps", systemImage: "plus") }
                }
            }
            if controller.config.blockedApps.isEmpty {
                HStack(spacing: FLSpacing.md) {
                    Text("Add the apps that pull you away, and Quietwhile holds them back during focus.")
                        .font(FLTypography.body)
                        .foregroundStyle(Color.flInkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button { controller.addBlockedAppFromPanel() } label: { Label("Add apps", systemImage: "plus") }
                        .buttonStyle(FLActionButtonStyle(variant: .primary, minHeight: 34))
                }
                .padding(.vertical, 14)
                FLRowDivider()
            }
            ForEach(apps) { app in
                BlockedAppRow(app: app, openRow: $openRow)
                FLRowDivider()
            }
        }
    }
}

/// "Apps" or "Websites" over a hairline, with the way to add one on the right.
struct GuardedHeading<Action: View>: View {
    let title: String
    @ViewBuilder var action: () -> Action

    var body: some View {
        HStack {
            Text(title)
                .font(FLTypography.title)
                .foregroundStyle(Color.flInk)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            // The words line up with the switches under them; the button's
            // own padding hangs outside.
            action()
                .buttonStyle(FLActionButtonStyle(variant: .quiet, minHeight: 28))
                .padding(.trailing, -FLActionButtonStyle.quietPadding)
        }
        .frame(minHeight: 28)
        .padding(.bottom, 6)
        FLRowDivider()
    }
}

/// One guarded thing: what it is, what happens when you reach for it, and
/// its switch. The rest of the row opens its options.
struct GuardedRow<Icon: View, Options: View>: View {
    let id: String
    let name: String
    let promise: String
    var isWarning = false
    let blockedToday: Int
    @Binding var isOn: Bool
    @Binding var openRow: String?
    let onRemove: () -> Void
    @ViewBuilder var icon: () -> Icon
    @ViewBuilder var options: () -> Options

    @State private var isHovered = false

    private var isOpen: Bool { openRow == id }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 14) {
                Button { openRow = isOpen ? nil : id } label: {
                    HStack(spacing: 14) {
                        icon().frame(width: 38, height: 38)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(name)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(isOn ? Color.flInk : Color.flInkSoft)
                                .lineLimit(1)
                                .truncationMode(.middle)
                            sentence
                                .font(FLTypography.callout)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(isOpen || isHovered ? Color.flInk : Color.flInkSoft)
                            .rotationEffect(.degrees(isOpen ? 90 : 0))
                            .accessibilityHidden(true)
                    }
                    .frame(minHeight: 62)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                // Only for a name too long for its row; over any other, the
                // tooltip would cover the sentence to repeat the name.
                .help(name.count > 60 ? name : "")
                .accessibilityHint(isOpen ? "Closes its options" : "Shows its options")

                FLSwitch(isOn: $isOn, label: "Guard \(name)")
            }

            if isOpen {
                HStack(spacing: 12) {
                    options()
                    Spacer(minLength: 0)
                    Button("Remove", action: onRemove)
                        .buttonStyle(FLActionButtonStyle(variant: .destructiveQuiet, minHeight: 28))
                        .padding(.trailing, -FLActionButtonStyle.quietPadding)
                        .accessibilityLabel("Remove \(name)")
                }
                .font(FLTypography.callout)
                .foregroundStyle(Color.flInkSoft)
                .padding(.leading, 52)
                .padding(.bottom, 14)
                .transition(.opacity)
            }
        }
        .clipped()
        .onHover { isHovered = $0 }
        .animation(FLAnimation.quick, value: isHovered)
        .accessibilityAction(named: "Remove \(name)", onRemove)
    }

    private var sentence: Text {
        let promise = Text(promise).foregroundStyle(isWarning ? Color.flDanger : Color.flInkSoft)
        guard blockedToday > 0 else { return promise }
        let times = blockedToday == 1 ? "once" : "\(blockedToday) times"
        return promise + Text(" · Held back \(times) today").foregroundStyle(Color.flInkSoft)
    }
}

private struct BlockedAppRow: View {
    @EnvironmentObject private var controller: MenuBarController
    let app: BlockedApp
    @Binding var openRow: String?

    /// A behaviour waiting on "this ends your calls" being confirmed.
    @State private var pendingBehavior: BlockerMode??

    private var behavior: BlockerMode {
        app.effectiveBehavior(default: controller.config.blockerMode)
    }

    private var quitsCalls: Bool {
        app.isEnabled && app.isCallingApp && behavior == .quitApp
    }

    /// What happens when you reach for it.
    private var promise: String {
        guard app.isEnabled else { return "Off. Opens as usual during focus" }
        switch behavior {
        case .guardScreen: return app.isCallingApp ? "Covered by “Not now.” Calls keep going" : "Covered by “Not now.”"
        case .hideOnly: return "Hidden the moment it opens"
        case .quitApp: return app.isCallingApp ? "Closed when it opens, which ends its calls" : "Closed when it opens"
        }
    }

    var body: some View {
        GuardedRow(
            id: "app:" + app.bundleId,
            name: app.name,
            promise: promise,
            isWarning: quitsCalls,
            blockedToday: controller.blockedTodayCount(for: app),
            isOn: Binding(get: { app.isEnabled }, set: { controller.setBlockedApp(app, enabled: $0) }),
            openRow: $openRow,
            onRemove: { controller.removeBlockedApp(app) }
        ) {
            // Fainter when off, but still in its own colours: gray reads as
            // broken or missing.
            FLAppIcon(bundleId: app.bundleId, size: 38)
                .opacity(app.isEnabled ? 1 : 0.5)
        } options: {
            FLSegmentedControl(
                options: BlockerMode.allCases,
                selection: Binding(get: { behavior }, set: { choose($0) }),
                title: \.displayName,
                accessibilityLabel: "Behaviour for \(app.name)"
            )
            .disabled(!app.isEnabled)

            if app.behavior == nil {
                Text("Your default")
                    .help("Follows the default guarding behaviour in Settings")
            } else {
                Button("Use default") { choose(nil) }
                    .buttonStyle(FLLinkButtonStyle(tint: .flInkSoft))
                    .help("Follow the default in Settings: \(controller.config.blockerMode.displayName)")
            }
        }
        .contextMenu {
            Button("Copy Bundle Identifier") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(app.bundleId, forType: .string)
            }
            Divider()
            Button("Remove \(app.name)", role: .destructive) {
                controller.removeBlockedApp(app)
            }
        }
        .alert(
            "Quit \(app.name) during focus?",
            isPresented: Binding(
                get: { pendingBehavior != nil },
                set: { if !$0 { pendingBehavior = nil } }
            )
        ) {
            Button("Keep \(behavior.displayName)", role: .cancel) {
                pendingBehavior = nil
            }
            Button("Quit It Anyway", role: .destructive) {
                if let choice = pendingBehavior {
                    controller.setBlockedApp(app, behavior: choice)
                }
                pendingBehavior = nil
            }
        } message: {
            Text("Quitting \(app.name) ends any call it’s on. Guard Screen keeps the call going and just keeps the window out of reach.")
        }
    }

    /// Choosing to quit an app you call people on asks first.
    private func choose(_ mode: BlockerMode?) {
        let effective = mode ?? controller.config.blockerMode
        if app.isCallingApp, effective == .quitApp, behavior != .quitApp {
            pendingBehavior = .some(mode)
        } else {
            controller.setBlockedApp(app, behavior: mode)
        }
    }
}

extension BlockedApp {
    /// Apps people sit on calls in. Quitting one hangs up on whoever is there,
    /// which is the one thing Quietwhile promises not to do by default.
    var isCallingApp: Bool {
        Self.callingBundleIds.contains(bundleId.lowercased())
    }

    private static let callingBundleIds: Set<String> = [
        "com.hnc.discord", "com.hnc.discordptb", "com.hnc.discordcanary",
        "com.apple.facetime", "us.zoom.xos", "com.tinyspeck.slackmacgap",
        "com.microsoft.teams", "com.microsoft.teams2", "net.whatsapp.whatsapp",
        "desktop.whatsapp", "com.skype.skype", "ru.keepcoder.telegram",
        "org.telegram.desktop", "org.whispersystems.signal-desktop", "com.webex.meetingmanager",
    ]
}
