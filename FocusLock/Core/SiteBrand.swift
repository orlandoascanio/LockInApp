import Foundation

/// The logo and colours of a well-known website, so the list of guarded sites
/// can be read at a glance. All of it ships with the app: asking a service for
/// a site's icon would tell it which sites are guarded here.
///
/// The logos are from Simple Icons 16.41.0 (CC0; the marks remain their
/// owners') and stand in `Assets.xcassets/Sites` under the same names. That set
/// has no LinkedIn, Amazon, Yahoo or Outlook, among others; a site without a
/// logo shows its first letter.
public struct SiteBrand: Equatable {
    /// The image's name in the asset catalog's `Sites` folder.
    public let logo: String
    /// The tile behind the logo: one colour, or a gradient from the bottom
    /// left to the top right.
    public let tile: [String]
    public let glyph: String
    public let domains: [String]

    private init(_ logo: String, tile: [String] = ["#FFFFFF"], glyph: String, on domains: String) {
        self.logo = logo
        self.tile = tile
        self.glyph = glyph
        self.domains = domains.split(separator: " ").map(String.init)
    }

    /// The brand of a host or a guarded pattern (`m.youtube.com`,
    /// `reddit.com/r/all`). The most exact domain wins, so `mail.google.com`
    /// is Gmail and any other part of Google is Google.
    public static func of(_ site: String) -> SiteBrand? {
        var labels = SitePattern.split(site.lowercased()).host.split(separator: ".")
        while labels.count >= 2 {
            if let brand = byDomain[labels.joined(separator: ".")] { return brand }
            labels.removeFirst()
        }
        return nil
    }

    private static let byDomain: [String: SiteBrand] = Dictionary(
        all.flatMap { brand in brand.domains.map { ($0, brand) } },
        uniquingKeysWith: { first, _ in first }
    )

    private static let instagram = ["#FEDA75", "#FA7E1E", "#D62976", "#962FBF", "#4F5BD5"]

    public static let all: [SiteBrand] = [
        SiteBrand("youtubemusic", glyph: "#FF0000", on: "music.youtube.com"),
        SiteBrand("youtube", glyph: "#FF0000", on: "youtube.com youtu.be youtube-nocookie.com"),
        SiteBrand("gmail", glyph: "#EA4335", on: "gmail.com mail.google.com"),
        SiteBrand("googledrive", glyph: "#4285F4", on: "drive.google.com"),
        SiteBrand("googlecalendar", glyph: "#4285F4", on: "calendar.google.com"),
        SiteBrand("googlemaps", glyph: "#4285F4", on: "maps.google.com"),
        SiteBrand("googlenews", glyph: "#174EA6", on: "news.google.com"),
        SiteBrand("googlephotos", glyph: "#4285F4", on: "photos.google.com"),
        SiteBrand("googlemeet", glyph: "#00897B", on: "meet.google.com"),
        SiteBrand("googlegemini", glyph: "#8E75B2", on: "gemini.google.com"),
        SiteBrand("google", glyph: "#4285F4", on: "google.com"),
        SiteBrand("reddit", tile: ["#FF4500"], glyph: "#FFFFFF", on: "reddit.com redd.it"),
        SiteBrand("x", tile: ["#000000"], glyph: "#FFFFFF", on: "x.com twitter.com t.co"),
        SiteBrand("instagram", tile: instagram, glyph: "#FFFFFF", on: "instagram.com"),
        SiteBrand("facebook", glyph: "#0866FF", on: "facebook.com fb.com"),
        SiteBrand("messenger", glyph: "#0866FF", on: "messenger.com"),
        SiteBrand("threads", tile: ["#000000"], glyph: "#FFFFFF", on: "threads.net threads.com"),
        SiteBrand("tiktok", tile: ["#000000"], glyph: "#FFFFFF", on: "tiktok.com"),
        SiteBrand("snapchat", tile: ["#FFFC00"], glyph: "#000000", on: "snapchat.com"),
        SiteBrand("discord", tile: ["#5865F2"], glyph: "#FFFFFF", on: "discord.com discord.gg discordapp.com"),
        SiteBrand("whatsapp", tile: ["#25D366"], glyph: "#FFFFFF", on: "whatsapp.com"),
        SiteBrand("telegram", glyph: "#26A5E4", on: "telegram.org t.me"),
        SiteBrand("signal", tile: ["#3B45FD"], glyph: "#FFFFFF", on: "signal.org"),
        SiteBrand("pinterest", glyph: "#BD081C", on: "pinterest.com pinterest.co.uk pinterest.es pinterest.fr pinterest.de pin.it"),
        SiteBrand("tumblr", tile: ["#36465D"], glyph: "#FFFFFF", on: "tumblr.com"),
        SiteBrand("bluesky", glyph: "#1185FE", on: "bsky.app"),
        SiteBrand("mastodon", glyph: "#6364FF", on: "mastodon.social joinmastodon.org"),
        SiteBrand("netflix", tile: ["#000000"], glyph: "#E50914", on: "netflix.com"),
        SiteBrand("hbomax", tile: ["#000000"], glyph: "#FFFFFF", on: "hbomax.com max.com"),
        SiteBrand("paramountplus", tile: ["#0064FF"], glyph: "#FFFFFF", on: "paramountplus.com"),
        SiteBrand("appletv", tile: ["#000000"], glyph: "#FFFFFF", on: "tv.apple.com"),
        SiteBrand("plex", tile: ["#1F2326"], glyph: "#EBAF00", on: "plex.tv"),
        SiteBrand("crunchyroll", glyph: "#FF5E00", on: "crunchyroll.com"),
        SiteBrand("twitch", tile: ["#9146FF"], glyph: "#FFFFFF", on: "twitch.tv"),
        SiteBrand("kick", tile: ["#000000"], glyph: "#53FC19", on: "kick.com"),
        SiteBrand("vimeo", tile: ["#1AB7EA"], glyph: "#FFFFFF", on: "vimeo.com"),
        SiteBrand("dailymotion", tile: ["#000000"], glyph: "#FFFFFF", on: "dailymotion.com"),
        SiteBrand("bilibili", glyph: "#00A1D6", on: "bilibili.com"),
        SiteBrand("spotify", tile: ["#000000"], glyph: "#1ED760", on: "spotify.com"),
        SiteBrand("applemusic", glyph: "#FA243C", on: "music.apple.com"),
        SiteBrand("soundcloud", tile: ["#FF5500"], glyph: "#FFFFFF", on: "soundcloud.com"),
        SiteBrand("deezer", glyph: "#A238FF", on: "deezer.com"),
        SiteBrand("github", glyph: "#181717", on: "github.com"),
        SiteBrand("gitlab", glyph: "#FC6D26", on: "gitlab.com"),
        SiteBrand("stackoverflow", glyph: "#F58025", on: "stackoverflow.com"),
        SiteBrand("ycombinator", glyph: "#F0652F", on: "news.ycombinator.com ycombinator.com"),
        SiteBrand("producthunt", glyph: "#DA552F", on: "producthunt.com"),
        SiteBrand("devdotto", glyph: "#0A0A0A", on: "dev.to"),
        SiteBrand("notion", glyph: "#000000", on: "notion.so notion.com"),
        SiteBrand("figma", glyph: "#F24E1E", on: "figma.com"),
        SiteBrand("linear", glyph: "#5E6AD2", on: "linear.app"),
        SiteBrand("trello", tile: ["#0052CC"], glyph: "#FFFFFF", on: "trello.com"),
        SiteBrand("zoom", tile: ["#0B5CFF"], glyph: "#FFFFFF", on: "zoom.us zoom.com"),
        SiteBrand("claude", glyph: "#D97757", on: "claude.ai"),
        SiteBrand("perplexity", glyph: "#1FB8CD", on: "perplexity.ai"),
        SiteBrand("duckduckgo", glyph: "#DE5833", on: "duckduckgo.com"),
        SiteBrand("protonmail", glyph: "#6D4AFF", on: "mail.proton.me proton.me"),
        SiteBrand("wikipedia", glyph: "#000000", on: "wikipedia.org"),
        SiteBrand("quora", tile: ["#B92B27"], glyph: "#FFFFFF", on: "quora.com"),
        SiteBrand("medium", glyph: "#000000", on: "medium.com"),
        SiteBrand("substack", tile: ["#FF6719"], glyph: "#FFFFFF", on: "substack.com"),
        SiteBrand("patreon", tile: ["#000000"], glyph: "#FFFFFF", on: "patreon.com"),
        SiteBrand("fandom", glyph: "#FA005A", on: "fandom.com"),
        SiteBrand("newyorktimes", glyph: "#000000", on: "nytimes.com"),
        SiteBrand("theguardian", tile: ["#052962"], glyph: "#FFFFFF", on: "theguardian.com"),
        SiteBrand("cnn", tile: ["#CC0000"], glyph: "#FFFFFF", on: "cnn.com"),
        SiteBrand("buzzfeed", glyph: "#EE3322", on: "buzzfeed.com"),
        SiteBrand("flipboard", glyph: "#E12828", on: "flipboard.com"),
        SiteBrand("feedly", glyph: "#2BB24C", on: "feedly.com"),
        SiteBrand("9gag", tile: ["#000000"], glyph: "#FFFFFF", on: "9gag.com"),
        SiteBrand("imgur", tile: ["#2B2D33"], glyph: "#1BB76E", on: "imgur.com"),
        SiteBrand("imdb", tile: ["#F5C518"], glyph: "#000000", on: "imdb.com"),
        SiteBrand("letterboxd", glyph: "#202830", on: "letterboxd.com"),
        SiteBrand("goodreads", glyph: "#1E1914", on: "goodreads.com"),
        SiteBrand("wattpad", tile: ["#FF500A"], glyph: "#FFFFFF", on: "wattpad.com"),
        SiteBrand("archiveofourown", glyph: "#990000", on: "archiveofourown.org"),
        SiteBrand("deviantart", tile: ["#000000"], glyph: "#05CC47", on: "deviantart.com"),
        SiteBrand("artstation", glyph: "#13AFF0", on: "artstation.com"),
        SiteBrand("behance", tile: ["#1769FF"], glyph: "#FFFFFF", on: "behance.net"),
        SiteBrand("dribbble", glyph: "#EA4C89", on: "dribbble.com"),
        SiteBrand("steam", tile: ["#000000"], glyph: "#FFFFFF", on: "steampowered.com steamcommunity.com"),
        SiteBrand("roblox", glyph: "#000000", on: "roblox.com"),
        SiteBrand("epicgames", tile: ["#000000"], glyph: "#FFFFFF", on: "epicgames.com"),
        SiteBrand("playstation", tile: ["#0070D1"], glyph: "#FFFFFF", on: "playstation.com"),
        SiteBrand("chessdotcom", glyph: "#81B64C", on: "chess.com"),
        SiteBrand("lichess", glyph: "#000000", on: "lichess.org"),
        SiteBrand("duolingo", tile: ["#58CC02"], glyph: "#FFFFFF", on: "duolingo.com"),
        SiteBrand("ebay", glyph: "#E53238", on: "ebay.com ebay.co.uk ebay.de"),
        SiteBrand("etsy", tile: ["#F16521"], glyph: "#FFFFFF", on: "etsy.com"),
        SiteBrand("aliexpress", tile: ["#FF4747"], glyph: "#FFFFFF", on: "aliexpress.com"),
        SiteBrand("zalando", glyph: "#FF6900", on: "zalando.com zalando.de zalando.es"),
        SiteBrand("ikea", glyph: "#0058A3", on: "ikea.com"),
        SiteBrand("target", glyph: "#CC0000", on: "target.com"),
        SiteBrand("nike", glyph: "#111111", on: "nike.com"),
        SiteBrand("uniqlo", tile: ["#FF0000"], glyph: "#FFFFFF", on: "uniqlo.com"),
        SiteBrand("airbnb", glyph: "#FF5A5F", on: "airbnb.com"),
        SiteBrand("bookingdotcom", tile: ["#003A9A"], glyph: "#FFFFFF", on: "booking.com"),
        SiteBrand("tinder", glyph: "#FF6B6B", on: "tinder.com"),
        SiteBrand("strava", tile: ["#FC4C02"], glyph: "#FFFFFF", on: "strava.com"),
        SiteBrand("vk", tile: ["#0077FF"], glyph: "#FFFFFF", on: "vk.com"),
        SiteBrand("sinaweibo", glyph: "#E6162D", on: "weibo.com"),
        SiteBrand("naver", tile: ["#03C75A"], glyph: "#FFFFFF", on: "naver.com"),
        SiteBrand("line", tile: ["#00C300"], glyph: "#FFFFFF", on: "line.me"),
        SiteBrand("kakaotalk", tile: ["#FFCD00"], glyph: "#000000", on: "kakaotalk.com kakao.com"),
        SiteBrand("tradingview", tile: ["#000000"], glyph: "#FFFFFF", on: "tradingview.com"),
        SiteBrand("coinbase", tile: ["#0052FF"], glyph: "#FFFFFF", on: "coinbase.com"),
        SiteBrand("binance", tile: ["#1E2026"], glyph: "#F0B90B", on: "binance.com"),
        SiteBrand("robinhood", tile: ["#CCFF00"], glyph: "#000000", on: "robinhood.com"),
    ]
}
