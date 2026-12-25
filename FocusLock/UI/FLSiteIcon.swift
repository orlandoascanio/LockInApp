import AppKit
import FocusLockCore
import SwiftUI

/// A website's icon, drawn like the app icons beside it: its logo when it is a
/// well-known one, its first letter otherwise. Nothing is fetched.
struct FLSiteIcon: View {
    /// A host or a guarded pattern.
    let site: String
    /// As for `FLAppIcon`: the square the artwork stands in, a tenth in from
    /// each side.
    var size: CGFloat = 38
    var isDimmed = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.185, style: .continuous)
        Group {
            if let brand = SiteBrand.of(site) {
                shape
                    .fill(LinearGradient(colors: brand.tile.map(Self.color), startPoint: .bottomLeading, endPoint: .topTrailing))
                    .overlay {
                        Image("Sites/\(brand.logo)")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .foregroundStyle(Self.color(brand.glyph))
                            .padding(size * 0.15)
                    }
            } else {
                shape
                    .fill(Color.flSurface)
                    .overlay {
                        Text(SitePattern.split(site).host.prefix(1).uppercased())
                            .font(.system(size: size * 0.4, weight: .semibold))
                            .foregroundStyle(Color.flInk)
                    }
            }
        }
        .overlay(shape.strokeBorder(Color.flHairline, lineWidth: size < 24 ? 0.5 : 1))
        .padding(size * 0.09)
        .frame(width: size, height: size)
        .opacity(isDimmed ? 0.5 : 1)
        .accessibilityHidden(true)
    }

    private static func color(_ hex: String) -> Color { Color(nsColor: NSColor(hex: hex)) }
}
