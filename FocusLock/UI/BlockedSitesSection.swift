import AppKit
import FocusLockCore
import SwiftUI

/// Websites guarded during focus. No browser extension: Quietwhile asks the
/// browser for its current tab through Apple Events and swaps a blocked page
/// out for its own.
struct BlockedSitesSection: View {
    @EnvironmentObject private var controller: MenuBarController
    /// The ones to list, after the page's filter.
    let sites: [BlockedSite]
    let isFiltering: Bool
    @Binding var openRow: String?
    @State private var entry = ""
    @State private var isAdding = false
    @FocusState private var isTyping: Bool

    private var isEmpty: Bool { controller.config.blockedSites.isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GuardedHeading(title: "Websites") {
                if !isEmpty {
                    Button {
                        isAdding.toggle()
                        isTyping = isAdding
                    } label: {
                        if isAdding { Text("Done") } else { Label("Add website", systemImage: "plus") }
                    }
                }
            }

            if let browser = controller.browserPermissionProblem {
                BrowserPermissionBanner(permissions: controller.permissions) {
                    permissionBanner(for: browser)
                }
                .padding(.vertical, 12)
                FLRowDivider()
            }

            if (isAdding || isEmpty) && !isFiltering {
                addRow
                FLRowDivider()
            }

            ForEach(sites) { site in
                BlockedSiteRow(site: site, openRow: $openRow)
                FLRowDivider()
            }

            BrowserAccessNote(
                permissions: controller.permissions,
                asks: !isEmpty,
                alreadyAsking: controller.browserPermissionProblem
            )
            .padding(.top, 10)
        }
    }

    private var addRow: some View {
        HStack(spacing: 10) {
            TextField(
                "Website to guard",
                text: $entry,
                prompt: .flPrompt("youtube.com, or reddit.com/r/all for just a section")
            )
            .flField(focused: isTyping)
            .focused($isTyping)
            .onAppear { if isAdding { isTyping = true } }
            .onSubmit(add)
            .onExitCommand {
                entry = ""
                isAdding = false
            }

            Button("Add", action: add)
                .buttonStyle(FLActionButtonStyle(variant: .secondary, minHeight: 30))
                .disabled(entry.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(.vertical, 14)
    }

    /// Stays open for the next one: sites tend to be added a few at a time.
    private func add() {
        guard controller.addBlockedSite(entry) else { return }
        entry = ""
        isAdding = true
        isTyping = true
    }

    @ViewBuilder
    private func permissionBanner(for browser: SupportedBrowser) -> some View {
        if controller.permissions.state(for: browser) == .denied {
            deniedBanner(for: browser)
        } else {
            askBanner(for: browser)
        }
    }

    /// The browser has never been asked: say what the request is for, and let
    /// the button bring up the macOS dialog.
    private func askBanner(for browser: SupportedBrowser) -> some View {
        FLCallout(
            tone: .warning,
            systemImage: "globe",
            title: "\(browser.displayName) needs your OK before websites can be guarded in it",
            detail: "Quietwhile asks \(browser.displayName) for the address of the tab in front. Only the address, only during focus. Never page contents or history. macOS will ask you to confirm."
        ) {
            Button("Allow \(browser.displayName)…") { controller.permissions.requestBrowser(browser) }
                .buttonStyle(FLActionButtonStyle(variant: .secondary, minHeight: 28))
        }
    }

    private func deniedBanner(for browser: SupportedBrowser) -> some View {
        FLCallout(
            tone: .problem,
            systemImage: "exclamationmark.triangle.fill",
            title: "Quietwhile isn't allowed to read \(browser.displayName)'s tabs",
            detail: "Turn on \(browser.displayName) under Quietwhile in System Settings › Privacy & Security › Automation, then try again."
        ) {
            Button("Open Automation Settings") { controller.openAutomationSettings() }
                .buttonStyle(FLActionButtonStyle(variant: .secondary, minHeight: 28))
            Button("I fixed it — try again") { controller.retryBrowserPermission() }
                .buttonStyle(FLLinkButtonStyle(tint: .flInkSoft))
        }
    }
}

private struct BlockedSiteRow: View {
    @EnvironmentObject private var controller: MenuBarController
    let site: BlockedSite
    @Binding var openRow: String?

    /// `reddit.com/r/all` guards that section and leaves the rest alone.
    private var reach: String {
        let (host, path) = SitePattern.split(site.pattern)
        return path.isEmpty ? "Covers all of \(host), subdomains too." : "Only this section. The rest of \(host) stays open."
    }

    var body: some View {
        GuardedRow(
            id: "site:" + site.id.uuidString,
            name: site.pattern,
            promise: site.isEnabled ? "The tab turns into “Not now.”" : "Off. Opens as usual during focus",
            blockedToday: controller.blockedTodayCount(for: site),
            isOn: Binding(get: { site.isEnabled }, set: { controller.setBlockedSite(site, enabled: $0) }),
            openRow: $openRow,
            onRemove: { controller.removeBlockedSite(site) }
        ) {
            FLSiteIcon(site: site.pattern, isDimmed: !site.isEnabled)
        } options: {
            Text(reach)
        }
        .contextMenu {
            Button("Copy Address") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(site.pattern, forType: .string)
            }
            Divider()
            Button("Remove \(site.pattern)", role: .destructive) {
                controller.removeBlockedSite(site)
            }
        }
    }
}

/// Redraws its content when a permission changes: the controller publishes
/// which browser has a problem, but not the state of each permission.
private struct BrowserPermissionBanner<Content: View>: View {
    @ObservedObject var permissions: PermissionCenter
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
    }
}

/// Which browsers work, and a button for each installed one that has yet to
/// allow it. It says what the permission is for, because the button brings up
/// the macOS dialog.
private struct BrowserAccessNote: View {
    @ObservedObject var permissions: PermissionCenter
    /// There is nothing to allow until a website is guarded.
    let asks: Bool
    /// The browser the callout above is already asking about.
    let alreadyAsking: SupportedBrowser?

    private var waiting: [SupportedBrowser] {
        guard asks else { return [] }
        return permissions.installedBrowsers.filter {
            $0 != alreadyAsking && permissions.state(for: $0) != .granted
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(note)
                .font(FLTypography.caption)
                .foregroundStyle(Color.flInkSoft)
                .fixedSize(horizontal: false, vertical: true)

            if !waiting.isEmpty {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { buttons }
                    VStack(alignment: .leading, spacing: 8) { buttons }
                }
            }
        }
        .onAppear { permissions.refresh() }
    }

    private var note: String {
        let support = "Works in Safari, Chrome, Arc, Brave, Edge, Vivaldi, Opera, and Chromium. Firefox can’t be guarded."
        guard !waiting.isEmpty else { return support }
        return support + " Quietwhile reads the address of the tab in front, only during focus, and macOS asks you to allow that once per browser."
    }

    private var buttons: some View {
        ForEach(waiting) { browser in
            Group {
                if permissions.pendingBrowser == browser {
                    Text("Waiting for your answer…")
                        .font(FLTypography.caption)
                        .foregroundStyle(Color.flInkSoft)
                        .frame(minHeight: 28)
                } else if permissions.state(for: browser) == .denied {
                    Button("Turn on \(browser.displayName) in Settings…") { permissions.openAutomationSettings() }
                        .buttonStyle(FLActionButtonStyle(variant: .secondary, minHeight: 28))
                } else {
                    Button("Allow \(browser.displayName)…") { permissions.requestBrowser(browser) }
                        .buttonStyle(FLActionButtonStyle(variant: .secondary, minHeight: 28))
                        .disabled(permissions.pendingBrowser != nil)
                }
            }
            .fixedSize()
        }
    }
}
