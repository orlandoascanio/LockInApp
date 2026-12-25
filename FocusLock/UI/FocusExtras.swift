import FocusLockCore
import SwiftUI

/// What the run that just ended added up to.
struct RecapRow: View {
    @EnvironmentObject private var controller: MenuBarController
    let recap: RunRecap

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Last run: \(recap.headline)")
                    .font(FLTypography.headline)
                    .foregroundStyle(Color.flInk)
                if let details {
                    details
                        .font(FLTypography.caption)
                        .foregroundStyle(Color.flInkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Button("Copy recap") {
                controller.copyRecap()
            }
            .buttonStyle(FLInlineButtonStyle())
        }
    }

    /// "Study 50m · Coding 25m · 1 goal done", each category in its colour.
    private var details: Text? {
        var parts = recap.categories.map { category in
            Text(category.name).foregroundStyle(Color.flCategoryInk(controller.config.task.position(ofCategory: category.name)))
                + Text(" \(RunRecap.duration(category.minutes))")
        }
        if recap.goalsDone > 0 {
            parts.append(Text("\(recap.goalsDone) goal\(recap.goalsDone == 1 ? "" : "s") done"))
        }
        guard let first = parts.first else { return nil }
        return parts.dropFirst().reduce(first) { $0 + Text(" · ") + $1 }
    }
}

/// The emergency exit. Typing the sentence starts a wait; the block ends only
/// when the wait runs out, and closing this sheet does not cancel it.
struct StrictEscapeSheet: View {
    @EnvironmentObject private var controller: MenuBarController
    @Environment(\.dismiss) private var dismiss
    @State private var typed = ""
    @State private var rejected = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Emergency exit")
                .font(FLTypography.micro)
                .foregroundStyle(Color.flDanger)
            Text("End this strict block early?")
                .font(FLTypography.display)
                .foregroundStyle(Color.flInk)

            if let escape = controller.strictEscape, let remaining = escape.remaining(at: Date()) {
                Text("The block ends in \(Self.format(remaining)). Leave this open or close it — either way, the wait keeps going. Change your mind and it stays locked.")
                    .font(FLTypography.body)
                    .foregroundStyle(Color.flInkSoft)
                    .fixedSize(horizontal: false, vertical: true)

                Text(Self.format(remaining))
                    .font(FLTypography.timer(44))
                    .monospacedDigit()
                    .foregroundStyle(Color.flInk)
                    .frame(maxWidth: .infinity)

                HStack {
                    Button("Keep the block") {
                        controller.cancelEscape()
                        dismiss()
                    }
                    .buttonStyle(FLActionButtonStyle(variant: .primary, minHeight: 36))
                    .keyboardShortcut(.defaultAction)
                    Spacer()
                    Button("Close") { dismiss() }
                        .buttonStyle(FLActionButtonStyle(variant: .quiet, minHeight: 36))
                }
            } else {
                Text("Type this sentence exactly. After that, Quietwhile waits \(Self.format(TimeInterval(controller.config.strict.escapeWaitSeconds))) before ending the block.")
                    .font(FLTypography.body)
                    .foregroundStyle(Color.flInkSoft)
                    .fixedSize(horizontal: false, vertical: true)

                Text(StrictEscape.phrase)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.flInk)
                    .textSelection(.disabled)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.flSunken, in: RoundedRectangle(cornerRadius: FLRadius.lg, style: .continuous))

                TextField("Type it here", text: $typed, prompt: .flPrompt("Type it here"))
                    .flField()
                    .onSubmit(submit)

                if rejected {
                    Text("That isn't the sentence. Every word counts.")
                        .font(FLTypography.caption)
                        .foregroundStyle(Color.flDanger)
                }

                HStack {
                    Button("Never mind") { dismiss() }
                        .buttonStyle(FLActionButtonStyle(variant: .primary, minHeight: 36))
                        .keyboardShortcut(.cancelAction)
                    Spacer()
                    Button("Start the wait", action: submit)
                        .buttonStyle(FLActionButtonStyle(variant: .destructive, minHeight: 36))
                        .disabled(typed.isEmpty)
                }
            }
        }
        .padding(28)
        .frame(width: 460)
        .background(Color.flCanvas)
        .onChange(of: controller.isStrictLocked) { _, locked in
            if !locked { dismiss() }
        }
    }

    private func submit() {
        rejected = !controller.beginEscape(typed: typed)
    }

    private static func format(_ seconds: TimeInterval) -> String {
        let whole = max(0, Int(seconds.rounded(.up)))
        return String(format: "%d:%02d", whole / 60, whole % 60)
    }
}

extension CheckInOutcome {
    /// Done in violet, progress in amber, stuck in the danger red: how it went, at a
    /// glance, and never "stuck" in the colour of success.
    var tint: Color {
        switch self {
        case .done: return .flAccentDeep
        case .progress: return .flWarningInk
        case .stuck: return .flDanger
        }
    }
}
