import AppKit
import SwiftUI

/// The schedule's warning as a small floating window, for people who have
/// turned the notch island off. It never takes the keyboard: someone typing
/// must not start or skip a block with a stray Return.
@MainActor
final class ScheduleWarningWindowController {
    var onAction: ((String) -> Void)?

    private var window: NSPanel?

    func show(_ moment: NotchMoment) {
        let panel = window ?? makePanel()
        window = panel
        panel.contentView = NSHostingView(rootView: ScheduleWarningView(moment: moment) { [weak self] id in
            self?.onAction?(id)
        })
        panel.setContentSize(panel.contentView?.fittingSize ?? NSSize(width: 460, height: 200))
        panel.center()
        panel.orderFrontRegardless()
    }

    var isShowing: Bool { window?.isVisible == true }

    func dismiss() {
        window?.orderOut(nil)
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: .zero,
            styleMask: [.titled, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.title = "Schedule"
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.becomesKeyOnlyIfNeeded = true
        return panel
    }
}

private struct ScheduleWarningView: View {
    let moment: NotchMoment
    let onAction: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(moment.eyebrow)
                    .foregroundStyle(Color.flAccentDeep)
                Spacer()
                if let end = moment.countsDownTo {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(NotchIslandContent.countdown(to: end, now: context.date))
                            .monospacedDigit()
                            .foregroundStyle(Color.flInkSoft)
                    }
                }
            }
            .font(.system(size: 13, weight: .semibold))

            Text(moment.title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.flInk)
            if let detail = moment.detail {
                Text(detail)
                    .font(FLTypography.callout)
                    .foregroundStyle(Color.flInkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 8) {
                ForEach(moment.actions) { action in
                    Button(action.title) { onAction(action.id) }
                        .buttonStyle(FLActionButtonStyle(variant: variant(action.role), minHeight: 34))
                }
            }
            .padding(.top, 12)
        }
        .padding(24)
        .frame(width: 460, alignment: .leading)
        .background(Color.flCanvas)
        .accessibilityElement(children: .contain)
    }

    private func variant(_ role: NotchMoment.Action.Role) -> FLActionButtonStyle.Variant {
        switch role {
        case .primary: return .primary
        case .secondary: return .secondary
        case .quiet: return .quiet
        }
    }
}
