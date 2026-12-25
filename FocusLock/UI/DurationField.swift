import FocusLockCore
import SwiftUI

/// A keyboard-first duration editor with minus and plus for small adjustments.
struct FLDurationField: View {
    let label: String
    @Binding var minutes: Int
    let range: ClosedRange<Int>

    @State private var text: String
    @FocusState private var isFocused: Bool

    init(label: String, minutes: Binding<Int>, range: ClosedRange<Int>) {
        self.label = label
        _minutes = minutes
        self.range = range
        _text = State(initialValue: String(minutes.wrappedValue))
    }

    var body: some View {
        HStack(spacing: FLSpacing.sm) {
            Text(label)
                .font(FLTypography.caption)
                .foregroundStyle(Color.flInkSoft)

            // Emptied, it shows the length you get by leaving it that way.
            TextField("\(label) duration", text: $text, prompt: .flPrompt(String(minutes)))
                .font(.system(size: 14, weight: .semibold))
                .multilineTextAlignment(.leading)
                .focused($isFocused)
                .flField(width: 64, focused: isFocused)
                .onSubmit(commit)
                .onExitCommand(perform: cancel)
                .accessibilityLabel("\(label) duration")
                .accessibilityHint("Enter \(range.lowerBound) to \(range.upperBound) minutes")
                .help("\(label): \(range.lowerBound)–\(range.upperBound) minutes")

            Text("min")
                .font(FLTypography.caption)
                .foregroundStyle(Color.flInkSoft)

            FLStepperButtons(
                label: "\(label) duration",
                onDecrement: { nudge(-step) },
                onIncrement: { nudge(step) },
                canDecrement: minutes > range.lowerBound,
                canIncrement: minutes < range.upperBound
            )
        }
        .onChange(of: isFocused) { _, focused in
            if !focused {
                commit()
            }
        }
        .onChange(of: text) { _, newValue in
            let digits = MinuteInput.digitsOnly(newValue)
            if digits != newValue {
                text = digits
                return
            }

            // No further digit can bring it back under the limit.
            if let parsed = MinuteInput.parseMinutes(digits), parsed > range.upperBound {
                text = String(range.upperBound)
            }
        }
        // On the way to 120 the field reads 1, then 12. Only the number you
        // stop at is a length, so it waits for a pause.
        .task(id: text) {
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled, let parsed = MinuteInput.parseMinutes(text),
                  range.contains(parsed), parsed != minutes else { return }
            minutes = parsed
        }
        .onChange(of: minutes) { _, newValue in
            // A preset or the ruler can change it while the field has focus.
            if MinuteInput.parseMinutes(text) != newValue {
                text = String(newValue)
            }
        }
        // Closing the popover right after typing still counts.
        .onDisappear(perform: commit)
    }

    /// Long focus ranges move in fives; nobody wants to click to 90 one minute
    /// at a time. Breaks stay precise.
    private var step: Int {
        range.upperBound > 60 ? 5 : 1
    }

    private func nudge(_ step: Int) {
        commit()
        minutes = min(range.upperBound, max(range.lowerBound, minutes + step))
        text = String(minutes)
    }

    private func commit() {
        guard let parsed = MinuteInput.parseMinutes(text) else {
            cancel()
            return
        }

        let clamped = min(range.upperBound, max(range.lowerBound, parsed))
        if clamped != minutes { minutes = clamped }
        text = String(clamped)
        isFocused = false
    }

    private func cancel() {
        text = String(minutes)
        isFocused = false
    }
}
