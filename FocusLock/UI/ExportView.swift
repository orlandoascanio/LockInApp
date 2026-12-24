import SwiftUI

struct ExportView: View {
    @EnvironmentObject private var controller: MenuBarController

    var body: some View {
        HStack(spacing: FLSpacing.sm) {
            Button("Export CSV") {
                controller.exportCSVFromPanel()
            }
            .buttonStyle(FLInlineButtonStyle())
            .accessibilityLabel("Export history as CSV")

            Button("Export JSON") {
                controller.exportJSONFromPanel()
            }
            .buttonStyle(FLInlineButtonStyle())
            .accessibilityLabel("Export history as JSON")
        }
        // As tall as the switcher it sits across from, so the two line up.
        .frame(height: 30)
        .disabled(controller.history.isEmpty)
        .accessibilityElement(children: .contain)
    }
}
