import Foundation
import WebKit

/// Which addresses open inside the app, and the script that removes Shorts.
enum Pages {
    static let home = URL(string: "https://m.youtube.com/")!

    /// YouTube and Google's sign-in only. Everything else opens in Safari,
    /// where the address is visible.
    static func opensInside(_ url: URL) -> Bool {
        guard url.scheme == "https", let host = url.host?.lowercased() else { return false }
        for site in ["youtube.com", "youtu.be", "google.com"] where host == site || host.hasSuffix("." + site) {
            return true
        }
        // Signing in passes through the country's own address, e.g. accounts.google.co.il.
        return host.range(of: #"^accounts\.google\.(com?\.)?[a-z]{2}$"#, options: .regularExpression) != nil
    }

    /// The same file that runs in Safari. The app does not read its @match
    /// lines, so the addresses are checked here.
    static func noShortsScript() -> WKUserScript {
        guard let file = Bundle.main.url(forResource: "youtube-no-shorts.user", withExtension: "js"),
              let source = try? String(contentsOf: file, encoding: .utf8) else {
            fatalError("youtube-no-shorts.user.js is missing from the app")
        }
        return WKUserScript(
            source: "if (/^(www|m)\\.youtube\\.com$/.test(location.hostname)) {\n\(source)\n}",
            injectionTime: .atDocumentStart, forMainFrameOnly: true, in: .defaultClient)
    }

    static func configuration() -> WKWebViewConfiguration {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = true
        config.preferences.isElementFullscreenEnabled = true
        // Named as the browser engine it is, so YouTube serves its Safari pages.
        config.applicationNameForUserAgent = "Version/18.0 Mobile/15E148 Safari/604.1"
        config.userContentController.addUserScript(noShortsScript())
        return config
    }
}
