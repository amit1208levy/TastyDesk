import WebKit
import XCTest
@testable import NoShorts

final class NoShortsTests: XCTestCase {
    func testOnlyYouTubeAndGoogleSignInOpenInside() {
        for inside in ["https://m.youtube.com/", "https://youtu.be/x", "https://accounts.google.com/signin",
                       "https://accounts.google.co.il/x", "https://accounts.google.de/x"] {
            XCTAssertTrue(Pages.opensInside(URL(string: inside)!), inside)
        }
        for outside in ["http://m.youtube.com/", "https://notyoutube.com/", "https://youtube.com.evil.com/",
                        "https://accounts.google.evil.com/", "vnd.youtube://x", "https://example.com/"] {
            XCTAssertFalse(Pages.opensInside(URL(string: outside)!), outside)
        }
    }

    /// The app's own script, in the iPhone's own browser engine.
    @MainActor
    func testShortsAreHiddenAndVideosAreNot() async throws {
        let web = WKWebView(frame: CGRect(x: 0, y: 0, width: 393, height: 800), configuration: Pages.configuration())
        web.loadHTMLString("""
        <body>
        <ytm-rich-section-renderer class="s"><ytm-shorts-lockup-view-model>s</ytm-shorts-lockup-view-model></ytm-rich-section-renderer>
        <ytd-rich-section-renderer class="s"><ytd-rich-shelf-renderer is-shorts>s</ytd-rich-shelf-renderer></ytd-rich-section-renderer>
        <ytm-video-with-context-renderer class="s"><a href="/shorts/a">s</a></ytm-video-with-context-renderer>
        <ytm-pivot-bar-item-renderer class="s">Shorts</ytm-pivot-bar-item-renderer>
        <ytm-video-with-context-renderer class="v"><a href="/watch?v=a">v</a></ytm-video-with-context-renderer>
        <ytm-pivot-bar-item-renderer class="v">Home</ytm-pivot-bar-item-renderer>
        </body>
        """, baseURL: Pages.home)
        let shown = "[...document.querySelectorAll('.s,.v')]"
            + ".filter(e => getComputedStyle(e).display !== 'none').map(e => e.className).join('')"
        var last = ""
        for _ in 0..<40 {
            try await Task.sleep(nanoseconds: 250_000_000)
            last = (try? await web.evaluateJavaScript(shown)) as? String ?? ""
            if last == "vv" { return }
        }
        XCTFail("Visible: \(last), expected vv")
    }
}
