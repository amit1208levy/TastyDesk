import UIKit
import WebKit

/// YouTube, with nothing around it. Swipe from the edge to go back, pull to refresh.
final class BrowserViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    private let web = WKWebView(frame: .zero, configuration: Pages.configuration())

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        web.navigationDelegate = self
        web.uiDelegate = self
        web.allowsBackForwardNavigationGestures = true
        web.isOpaque = false
        web.backgroundColor = .systemBackground
        web.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(web)
        NSLayoutConstraint.activate([
            web.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            web.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            web.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            web.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        let refresh = UIRefreshControl()
        refresh.addTarget(self, action: #selector(reload), for: .valueChanged)
        web.scrollView.refreshControl = refresh
        web.load(URLRequest(url: Pages.home))
    }

    @objc private func reload() {
        if web.url == nil { web.load(URLRequest(url: Pages.home)) } else { web.reload() }
    }

    private func openOutside(_ url: URL) {
        // Web pages only: links such as vnd.youtube:// would open the YouTube app.
        guard url.scheme == "https" || url.scheme == "http" else { return }
        UIApplication.shared.open(url)
    }

    // MARK: Navigation

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        // Frames inside a page, and new windows (createWebViewWith), are not page changes.
        guard let url = action.request.url, let frame = action.targetFrame, frame.isMainFrame else {
            return decisionHandler(.allow)
        }
        if Pages.opensInside(url) || url.scheme == "about" { return decisionHandler(.allow) }
        decisionHandler(.cancel)
        openOutside(url)
    }

    /// Links that ask for a new window: there is only this one.
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url {
            if Pages.opensInside(url) { webView.load(action.request) } else { openOutside(url) }
        }
        return nil
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        webView.scrollView.refreshControl?.endRefreshing()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        webView.scrollView.refreshControl?.endRefreshing()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        webView.scrollView.refreshControl?.endRefreshing()
        // Only a failed connection: a cancelled or replaced page load is not an error.
        guard (error as NSError).domain == NSURLErrorDomain,
              (error as NSError).code != NSURLErrorCancelled, presentedViewController == nil else { return }
        let alert = UIAlertController(title: "אין חיבור ליוטיוב", message: "בדוק את החיבור לאינטרנט ונסה שוב.",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "נסה שוב", style: .default) { [weak self] _ in self?.reload() })
        present(alert, animated: true)
    }

    /// iOS may drop a page kept in the background; without this it stays blank.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        reload()
    }
}
