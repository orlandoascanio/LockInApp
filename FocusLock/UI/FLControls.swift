import AppKit
import SwiftUI

// Controls drawn the way macOS draws its own, in the app's violet, so no screen
// mixes stock bezels painted in the Mac's accent colour with the palette.

/// Segmented control: a raised white segment on a sunken track, as AppKit
/// draws one, with arrow keys and VoiceOver to match.
struct FLSegmentedControl<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String
    var badge: (Option) -> Bool = { _ in false }
    var accessibilityLabel: String

    @Namespace private var segments
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button {
                    select(option)
                } label: {
                    HStack(spacing: 6) {
                        // Every segment is as wide as its semibold self, so
                        // the control doesn't change size with the choice.
                        Text(title(option))
                            .fontWeight(.semibold)
                            .hidden()
                            .overlay {
                                Text(title(option))
                                    .fontWeight(isSelected ? .semibold : .medium)
                                    .fixedSize()
                            }
                        if badge(option) {
                            // Amber: "needs your answer", as on the tab bar.
                            Circle().fill(Color.flWarningInk).frame(width: 6, height: 6)
                        }
                    }
                    .font(.system(size: 12.5))
                    .foregroundStyle(isSelected ? Color.flTabSelectedInk : Color.flInkSoft)
                    .opacity(isEnabled ? 1 : 0.5)
                    .padding(.horizontal, 14)
                    .frame(height: 26)
                    .matchedGeometryEffect(id: option, in: segments)
                    .contentShape(RoundedRectangle(cornerRadius: FLRadius.md, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }
        }
        // A selection is a place you are, so it is a raised chip rather than
        // the page's one violet fill. There is one, behind the segments, and
        // it slides to the new choice; with Reduce Motion it just moves.
        .background {
            if options.contains(selection) {
                RoundedRectangle(cornerRadius: FLRadius.md, style: .continuous)
                    .fill(Color.flTabSelected)
                    .shadow(color: .black.opacity(0.14), radius: 2, y: 1)
                    .matchedGeometryEffect(id: selection, in: segments, isSource: false)
            }
        }
        .animation(reduceMotion ? nil : FLAnimation.move, value: selection)
        .padding(2)
        .background(RoundedRectangle(cornerRadius: FLRadius.md + 2, style: .continuous).fill(Color.flSunken))
        .fixedSize()
        // Arrow keys step through the choices, as in a stock segmented control.
        .onMoveCommand { direction in
            guard let index = options.firstIndex(of: selection) else { return }
            switch direction {
            case .left where index > 0: select(options[index - 1])
            case .right where index < options.count - 1: select(options[index + 1])
            default: break
            }
        }
        // VoiceOver hears one picker with its choices, not a row of buttons.
        .accessibilityRepresentation {
            Picker(accessibilityLabel, selection: $selection) {
                ForEach(options, id: \.self) { option in
                    Text(title(option)).tag(option)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    /// Only the chip moves. What the choice shows swaps at once, as it does
    /// under the tab bar: fading two pages through each other is a blur of
    /// both.
    private func select(_ option: Option) {
        selection = option
    }
}

/// A pop-up button: the value, the up-down chevron, and a menu of choices,
/// drawn as AppKit draws one but without the Mac's accent colour.
struct FLMenuPicker<Option: Hashable>: View {
    let options: [Option]
    let selection: Option?
    let title: (Option) -> String
    let onSelect: (Option) -> Void
    var placeholder = "Choose…"
    var width: CGFloat?
    var extraItems: AnyView?
    var accessibilityLabel: String

    var body: some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button {
                    onSelect(option)
                } label: {
                    if option == selection {
                        Label(title(option), systemImage: "checkmark")
                    } else {
                        Text(title(option))
                    }
                }
            }
            if let extraItems {
                Divider()
                extraItems
            }
        } label: {
            HStack(spacing: 8) {
                Text(selection.map(title) ?? placeholder)
                    .font(FLTypography.body)
                    .foregroundStyle(selection == nil ? Color.flInkSoft : Color.flInk)
                    .lineLimit(1)
                Spacer(minLength: 4)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(Color.flInkSoft)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(width: width)
            .background(
                RoundedRectangle(cornerRadius: FLRadius.md, style: .continuous)
                    .fill(Color.flField)
                    .shadow(color: .black.opacity(0.05), radius: 1, y: 1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: FLRadius.md, style: .continuous)
                    .strokeBorder(Color.flFieldEdge, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        // `.borderlessButton` keeps only the label's text and draws its own
        // chrome; the button style with a plain button keeps the whole label.
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize(horizontal: width == nil, vertical: true)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(selection.map(title) ?? placeholder)
    }
}

/// Time of day in quarter hours, as minutes after midnight.
struct FLTimePicker: View {
    let label: String
    @Binding var minute: Int
    /// Off where the words around the pickers already say which is which;
    /// VoiceOver still hears the label.
    var showsLabel = true

    private static let options = Array(stride(from: 0, to: 24 * 60, by: 15))

    private static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()

    static func title(for minute: Int) -> String {
        let date = Calendar.current.date(bySettingHour: minute / 60, minute: minute % 60, second: 0, of: Date()) ?? Date()
        return formatter.string(from: date)
    }

    var body: some View {
        HStack(spacing: 8) {
            if showsLabel {
                Text(label)
                    .font(FLTypography.body)
                    .foregroundStyle(Color.flInkSoft)
            }
            FLMenuPicker(
                options: Self.options.contains(minute) ? Self.options : (Self.options + [minute]).sorted(),
                selection: minute,
                title: Self.title(for:),
                onSelect: { minute = $0 },
                width: 108,
                accessibilityLabel: label
            )
        }
    }
}

/// Strict, on or off: an open lock on a sunken chip, or a closed violet one.
/// The same chip wherever a block or a schedule is set up.
struct FLStrictChip: View {
    let isOn: Bool
    let accessibilityLabel: String
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: isOn ? "lock.fill" : "lock.open")
                    .font(.system(size: 10.5, weight: .semibold))
                    .contentTransition(reduceMotion ? .identity : .symbolEffect(.replace))
                    // As wide as the open lock, so the chip keeps its size.
                    .frame(width: 13)
                Text("Strict")
                    .font(.system(size: 12.5, weight: .semibold))
            }
            .foregroundStyle(isOn ? Color.flAccentDeep : Color.flInkSoft)
            .padding(.horizontal, 12)
            .frame(height: 28)
            .background(Capsule().fill(isOn ? Color.flAccentSoft : Color.flSunken))
            .flReach(4)
        }
        .buttonStyle(FLChipButtonStyle())
        .flReachCancelled(4)
        .animation(FLAnimation.quick, value: isOn)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(isOn ? "On" : "Off")
        .accessibilityAddTraits(.isToggle)
    }
}

/// For a chip or an icon that draws itself: gives under a click like every
/// other button, and fades when it can't be used.
struct FLChipButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        StyledLabel(configuration: configuration)
    }

    private struct StyledLabel: View {
        let configuration: Configuration
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .opacity(isEnabled ? 1 : 0.5)
                .flPressScale(configuration.isPressed)
        }
    }
}

/// An icon that removes the row it sits on: soft ink until the pointer is on
/// it, so a list isn't a column of red.
struct FLRemoveButton: View {
    let systemImage: String
    let label: String
    let action: () -> Void
    @State private var isPointerInside = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 13))
                .foregroundStyle(isPointerInside ? Color.flDanger : Color.flInkSoft)
                .frame(width: 30, height: 30)
                .background(Circle().fill(isPointerInside ? Color.flDanger.opacity(0.1) : .clear))
                .contentShape(Rectangle())
        }
        .buttonStyle(FLChipButtonStyle())
        .onHover { isPointerInside = $0 }
        .animation(FLAnimation.quick, value: isPointerInside)
        .help(label)
        .accessibilityLabel(label)
    }
}

/// The line at the foot of Blocked and Settings: what just happened, and the
/// way back when there is one.
struct FLStatusMessage: View {
    @EnvironmentObject private var controller: MenuBarController

    var body: some View {
        if let message = controller.settingsMessage {
            HStack(spacing: FLSpacing.md) {
                Text(message)
                    .font(FLTypography.callout)
                    .foregroundStyle(Color.flInk)
                    .fixedSize(horizontal: false, vertical: true)
                if controller.removedItem != nil {
                    Button("Undo") { controller.undoRemoval() }
                        .buttonStyle(FLLinkButtonStyle())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .transition(.opacity)
        }
    }
}

/// Minus and plus in one capsule, in place of the stock stepper arrows.
struct FLStepperButtons: View {
    let label: String
    let onDecrement: () -> Void
    let onIncrement: () -> Void
    var canDecrement = true
    var canIncrement = true

    var body: some View {
        HStack(spacing: 0) {
            step(systemImage: "minus", enabled: canDecrement, action: onDecrement)
                .accessibilityLabel("Decrease \(label.lowercased())")
            Rectangle().fill(Color.flFieldEdge).frame(width: 1, height: 16)
            step(systemImage: "plus", enabled: canIncrement, action: onIncrement)
                .accessibilityLabel("Increase \(label.lowercased())")
        }
        .background(RoundedRectangle(cornerRadius: FLRadius.md, style: .continuous).fill(Color.flField))
        .overlay(RoundedRectangle(cornerRadius: FLRadius.md, style: .continuous).strokeBorder(Color.flFieldEdge, lineWidth: 1))
    }

    private func step(systemImage: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(enabled ? Color.flInk : Color.flInkSoft.opacity(0.5))
                .frame(width: 28, height: 26)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .buttonRepeatBehavior(.enabled)
    }
}

/// Small push button, for inline actions like Save or Test: a raised white
/// capsule, as a stock push button is.
struct FLInlineButtonStyle: PrimitiveButtonStyle {
    var tint: Color = .flInk

    /// 26px to look at, 34px to click, without reaching a neighbour 8px away.
    private static let reach: CGFloat = 4

    func makeBody(configuration: Configuration) -> some View {
        Button(configuration)
            .buttonStyle(Face(tint: tint))
            .flReachCancelled(Self.reach)
    }

    private struct Face: ButtonStyle {
        let tint: Color

        func makeBody(configuration: Configuration) -> some View {
            StyledLabel(tint: tint, configuration: configuration)
        }
    }

    private struct StyledLabel: View {
        let tint: Color
        let configuration: ButtonStyleConfiguration
        @State private var isPointerInside = false
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            let hovered = isPointerInside && isEnabled
            configuration.label
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(isEnabled ? tint : Color.flInkSoft.opacity(0.55))
                .padding(.horizontal, 12)
                .frame(height: 26)
                .background(
                    Capsule()
                        .fill(configuration.isPressed ? Color.flSunken : Color.flTabSelected)
                        .shadow(color: .black.opacity(isEnabled ? 0.06 : 0), radius: 1, y: 1)
                )
                .overlay(Capsule().strokeBorder(Color.flFieldEdge.opacity(hovered ? 1 : 0.8), lineWidth: 1))
                .flReach(FLInlineButtonStyle.reach)
                .flPressScale(configuration.isPressed)
                .animation(FLAnimation.quick, value: hovered)
                .onHover { isPointerInside = $0 }
        }
    }
}
