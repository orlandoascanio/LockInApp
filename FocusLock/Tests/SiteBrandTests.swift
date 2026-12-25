import Foundation
import XCTest
@testable import FocusLockCore

final class SiteBrandTests: XCTestCase {
    func testTheMostExactDomainWins() {
        XCTAssertEqual(SiteBrand.of("youtube.com")?.logo, "youtube")
        XCTAssertEqual(SiteBrand.of("m.youtube.com")?.logo, "youtube")
        XCTAssertEqual(SiteBrand.of("music.youtube.com")?.logo, "youtubemusic")
        XCTAssertEqual(SiteBrand.of("gmail.com")?.logo, "gmail")
        XCTAssertEqual(SiteBrand.of("mail.google.com")?.logo, "gmail")
        XCTAssertEqual(SiteBrand.of("docs.google.com")?.logo, "google")
        XCTAssertEqual(SiteBrand.of("reddit.com/r/all")?.logo, "reddit")
        XCTAssertEqual(SiteBrand.of("Reddit.com")?.logo, "reddit")
    }

    func testLookalikesAndUnknownSitesHaveNone() {
        XCTAssertNil(SiteBrand.of("netflix.com.example.org"))
        XCTAssertNil(SiteBrand.of("notyoutube.com"))
        XCTAssertNil(SiteBrand.of("fox.com"))
        XCTAssertNil(SiteBrand.of("com"))
        XCTAssertNil(SiteBrand.of(""))
    }

    /// Every brand's logo is in the asset catalog, every logo there is used,
    /// and no site is claimed twice.
    func testTheTableMatchesTheAssetCatalog() throws {
        let folder = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Assets.xcassets/Sites")
        let logos = try FileManager.default.contentsOfDirectory(atPath: folder.path)
            .filter { $0.hasSuffix(".imageset") }
            .map { String($0.dropLast(".imageset".count)) }
        XCTAssertEqual(Set(SiteBrand.all.map(\.logo)), Set(logos))
        XCTAssertEqual(SiteBrand.all.count, logos.count)

        let domains = SiteBrand.all.flatMap(\.domains)
        XCTAssertEqual(Set(domains).count, domains.count)
        for domain in domains {
            XCTAssertEqual(SitePattern.normalize(domain), domain)
        }
        let hex = try NSRegularExpression(pattern: "^#[0-9A-F]{6}$")
        for colour in SiteBrand.all.flatMap({ $0.tile + [$0.glyph] }) {
            XCTAssertNotNil(hex.firstMatch(in: colour, range: NSRange(colour.startIndex..., in: colour)), colour)
        }
    }
}
