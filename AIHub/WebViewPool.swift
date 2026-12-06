import SwiftUI
import WebKit

final class WebViewCoordinator: NSObject, WKUIDelegate, WKNavigationDelegate {
    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }
}

final class WebViewStore: ObservableObject {
    private var webViews: [UUID: WKWebView] = [:]
    private let coordinator = WebViewCoordinator()

    func webView(for site: AISite) -> WKWebView {
        if let existing = webViews[site.id] {
            return existing
        }

        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true
        config.preferences.javaScriptCanOpenWindowsAutomatically = true

        let wv = WKWebView(frame: .zero, configuration: config)
        wv.uiDelegate = coordinator
        wv.navigationDelegate = coordinator
        wv.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_3 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.3 Mobile/15E148 Safari/604.1"
        wv.allowsBackForwardNavigationGestures = true

        if let url = URL(string: site.urlString) {
            wv.load(URLRequest(url: url))
        }

        webViews[site.id] = wv
        return wv
    }

    func reload(siteID: UUID) {
        webViews[siteID]?.reload()
    }

    func goBack(siteID: UUID) {
        if let wv = webViews[siteID], wv.canGoBack {
            wv.goBack()
        }
    }

    func goForward(siteID: UUID) {
        if let wv = webViews[siteID], wv.canGoForward {
            wv.goForward()
        }
    }
}

struct WebViewWrapper: UIViewRepresentable {
    let webView: WKWebView

    func makeUIView(context: Context) -> WKWebView {
        webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
