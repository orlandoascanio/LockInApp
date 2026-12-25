import AppKit
import FocusLockCore
import SwiftUI

/// Minutes on a strip you drag, with the needle at the middle. The needle
/// reads how long a block will be, and once one runs, how much of it is left,
/// so the same strip that was wound up winds down.
struct MinuteRuler: View {
    @ObservedObject var model: MinuteRulerModel
    let tint: Color
    /// Off while a block runs: it moves on its own then.
    let isAdjustable: Bool
    /// "50 minutes", for VoiceOver.
    let spokenValue: String

    @FocusState private var isFocused: Bool

    static let pointsPerMinute: CGFloat = 9
    private static let height: CGFloat = 58

    var body: some View {
        Canvas { context, size in draw(in: &context, size: size) }
            .frame(height: Self.height)
            // Always there, because the spring takes its frames from this view.
            .overlay { MinuteRulerInput(model: model, isEnabled: isAdjustable) }
            .overlay {
                if isFocused {
                    RoundedRectangle(cornerRadius: FLRadius.lg, style: .continuous)
                        .strokeBorder(Color.flAccentDeep, lineWidth: 1.5)
                        .padding(-4)
                }
            }
            .focusable(isAdjustable)
            .focused($isFocused)
            .focusEffectDisabled()
            .onMoveCommand { direction in
                switch direction {
                case .left, .down: model.nudge(-1)
                case .right, .up: model.nudge(1)
                default: break
                }
            }
            .help(isAdjustable ? "Drag to set how long" : "")
            .accessibilityElement()
            .accessibilityLabel(isAdjustable ? "Block length" : "Time left")
            .accessibilityValue(spokenValue)
            .accessibilityAdjustableAction { direction in
                guard isAdjustable else { return }
                model.nudge(direction == .increment ? 5 : -5)
            }
    }

    private func draw(in context: inout GraphicsContext, size: CGSize) {
        let middle = size.width / 2
        let reach = Int(middle / Self.pointsPerMinute) + 1
        let centre = Int(model.value.rounded())
        let baseline: CGFloat = 30

        for minute in max(0, centre - reach)...max(0, centre + reach) where minute <= Int(model.range.upperBound) {
            let x = middle + (CGFloat(minute) - model.value) * Self.pointsPerMinute
            let distance = abs(x - middle) / middle
            guard distance < 1 else { continue }
            // Falls away at the ends rather than being cut off.
            let presence = pow(1 - distance, 0.7)
            let isFive = minute % 5 == 0
            let height: CGFloat = isFive ? 18 : 10
            let isWithin = CGFloat(minute) <= model.value

            context.fill(
                Path(roundedRect: CGRect(x: x - 1, y: baseline - height, width: 2, height: height), cornerRadius: 1),
                with: .color((isWithin ? tint : Color.flInkSoft).opacity(presence * (isWithin ? 0.85 : 0.4)))
            )

            if minute % 10 == 0 {
                context.draw(
                    Text("\(minute)")
                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                        .foregroundStyle(Color.flInkSoft.opacity(min(1, presence * 1.6))),
                    at: CGPoint(x: x, y: baseline + 18)
                )
            }
        }

        context.fill(
            Path(roundedRect: CGRect(x: middle - 2, y: 0, width: 4, height: baseline + 4), cornerRadius: 2),
            with: .color(tint)
        )
    }
}

/// Where the strip is, and the physics of letting go of it. Everything starts
/// from the live value, so it can be caught mid-flight.
@MainActor
final class MinuteRulerModel: NSObject, ObservableObject {
    @Published private(set) var value: CGFloat = 50
    /// Held, thrown or settling.
    @Published private(set) var isMoving = false
    /// Moving because it was moved by hand, not to catch up with a length set
    /// elsewhere. Only then does the page read the time off the ruler.
    @Published private(set) var isLeading = false
    private static let longest = CGFloat(AppConfig.focusMinutesRange.upperBound)
    private(set) var range: ClosedRange<CGFloat> = 1...longest

    /// Told once, with where it will come to rest.
    var onCommit: (Int) -> Void = { _ in }

    private var target: CGFloat?
    private var velocity: CGFloat = 0
    private var displayLink: CADisplayLink?
    private var lastFrame: CFTimeInterval = 0
    private var lastDetent = 50
    weak var view: NSView?

    var minutes: Int { Int(min(range.upperBound, max(range.lowerBound, value)).rounded()) }

    /// Follows the clock while a block runs, and the settings between blocks.
    func follow(_ newValue: CGFloat, springing: Bool) {
        // In your hand, it answers to nothing else.
        if isMoving, target == nil { return }
        guard abs(newValue - (target ?? value)) > 0.0001 else { return }
        range = 1...max(Self.longest, newValue)
        // Already on its way somewhere, it turns from where it is.
        if springing, isMoving || abs(newValue - value) >= 0.5 {
            settle(at: newValue, velocity: velocity, commits: false)
        } else {
            value = newValue
            lastDetent = Int(newValue.rounded())
        }
    }

    func grab() {
        stop()
        isMoving = true
        isLeading = true
    }

    /// 1:1 with the pointer, giving way less and less past either end.
    func drag(to raw: CGFloat) {
        value = softened(raw)
        tick()
    }

    /// - Parameter velocity: minutes a second at the moment of release.
    func release(velocity: CGFloat) {
        // Where a scroll thrown this fast would come to rest.
        let rate: CGFloat = 0.994
        let projected = value + velocity / 1000 * rate / (1 - rate)
        // A throw lands on a five; placed by hand, it stays on the minute.
        let step: CGFloat = abs(velocity) > 12 ? 5 : 1
        let landing = min(range.upperBound, max(range.lowerBound, (projected / step).rounded() * step))
        settle(at: landing, velocity: velocity, commits: true)
    }

    func nudge(_ step: Int) {
        let from = (target ?? value).rounded()
        settle(at: min(range.upperBound, max(range.lowerBound, from + CGFloat(step))), velocity: velocity, commits: true)
    }

    private func settle(at landing: CGFloat, velocity: CGFloat, commits: Bool) {
        if commits { onCommit(Int(landing)) }
        guard !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion, let view, view.window != nil else {
            stop()
            value = landing
            lastDetent = Int(landing)
            return
        }
        target = landing
        self.velocity = velocity
        isMoving = true
        isLeading = commits
        guard displayLink == nil else { return }
        lastFrame = CACurrentMediaTime()
        let link = view.displayLink(target: self, selector: #selector(step(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    private func stop() {
        displayLink?.invalidate()
        displayLink = nil
        target = nil
        velocity = 0
        isMoving = false
        isLeading = false
    }

    /// A critically damped spring, 0.38 s: arrives without bouncing.
    @objc private func step(_ link: CADisplayLink) {
        guard let target else { return stop() }
        let now = CACurrentMediaTime()
        let elapsed = min(0.05, now - lastFrame)
        lastFrame = now
        let stiffness: CGFloat = 2 * .pi / 0.38
        let slices = max(1, Int((elapsed * 480).rounded(.up)))
        let slice = CGFloat(elapsed) / CGFloat(slices)
        var position = value
        for _ in 0..<slices {
            velocity += (-stiffness * stiffness * (position - target) - 2 * stiffness * velocity) * slice
            position += velocity * slice
        }
        if abs(position - target) < 0.01, abs(velocity) < 0.05 {
            value = target
            lastDetent = Int(target)
            stop()
        } else {
            value = position
            tick()
        }
    }

    private func softened(_ raw: CGFloat) -> CGFloat {
        let give: CGFloat = 24
        func resist(_ over: CGFloat) -> CGFloat { over * give * 0.55 / (give + 0.55 * over) }
        if raw < range.lowerBound { return range.lowerBound - resist(range.lowerBound - raw) }
        if raw > range.upperBound { return range.upperBound + resist(raw - range.upperBound) }
        return raw
    }

    /// A trackpad tap as each five goes under the needle.
    private func tick() {
        let now = minutes
        defer { lastDetent = now }
        guard now != lastDetent, now / 5 != lastDetent / 5 || now % 5 == 0 else { return }
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }
}

/// The pointer and the trackpad, straight from AppKit: a two-finger swipe
/// moves the strip as well as a drag does.
private struct MinuteRulerInput: NSViewRepresentable {
    let model: MinuteRulerModel
    let isEnabled: Bool

    func makeNSView(context: Context) -> InputView {
        let view = InputView()
        view.model = model
        model.view = view
        return view
    }

    func updateNSView(_ view: InputView, context: Context) {
        guard view.isEnabled != isEnabled else { return }
        view.isEnabled = isEnabled
        view.window?.invalidateCursorRects(for: view)
    }

    final class InputView: NSView {
        weak var model: MinuteRulerModel?
        var isEnabled = true
        private var grabbedAt: (x: CGFloat, value: CGFloat) = (0, 0)
        private var raw: CGFloat = 0
        private var trail: [(time: TimeInterval, value: CGFloat)] = []
        private var isSwiping = false

        override var mouseDownCanMoveWindow: Bool { false }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
        override func hitTest(_ point: NSPoint) -> NSView? { isEnabled ? super.hitTest(point) : nil }
        override func resetCursorRects() {
            if isEnabled { addCursorRect(bounds, cursor: .openHand) }
        }

        override func mouseDown(with event: NSEvent) {
            guard let model else { return }
            NSCursor.closedHand.push()
            model.grab()
            grabbedAt = (event.locationInWindow.x, model.value)
            trail = [(event.timestamp, model.value)]
        }

        override func mouseDragged(with event: NSEvent) {
            move(to: grabbedAt.value - (event.locationInWindow.x - grabbedAt.x) / MinuteRuler.pointsPerMinute, at: event.timestamp)
        }

        override func mouseUp(with event: NSEvent) {
            NSCursor.pop()
            model?.release(velocity: speed(at: event.timestamp))
        }

        override func scrollWheel(with event: NSEvent) {
            guard let model else { return }
            if event.phase == .began {
                isSwiping = abs(event.scrollingDeltaX) > abs(event.scrollingDeltaY)
                if isSwiping {
                    model.grab()
                    raw = model.value
                    trail = [(event.timestamp, raw)]
                }
            }
            // Up and down belongs to the page.
            guard isSwiping else { return super.scrollWheel(with: event) }
            // The throw is ours to project, so the system's own is ignored.
            guard event.momentumPhase.isEmpty else {
                if event.momentumPhase == .ended { isSwiping = false }
                return
            }
            if event.phase == .ended || event.phase == .cancelled {
                model.release(velocity: speed(at: event.timestamp))
                return
            }
            raw -= event.scrollingDeltaX / MinuteRuler.pointsPerMinute
            move(to: raw, at: event.timestamp)
        }

        private func move(to value: CGFloat, at time: TimeInterval) {
            model?.drag(to: value)
            trail.append((time, value))
            trail.removeAll { time - $0.time > 0.1 }
        }

        /// Over the last tenth of a second, so a pause before letting go is
        /// a placement and not a throw.
        private func speed(at time: TimeInterval) -> CGFloat {
            let recent = trail.filter { time - $0.time <= 0.1 }
            guard let first = recent.first, let last = recent.last, last.time - first.time > 0.008 else { return 0 }
            return (last.value - first.value) / CGFloat(last.time - first.time)
        }
    }
}
