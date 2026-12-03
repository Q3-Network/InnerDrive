import SwiftUI
import WebKit

struct PrivacyPolicyWebContentView: UIViewRepresentable {
    let pageURL: URL
    var onFinishedLoading: () -> Void
    var onClose: () -> Void

    func makeCoordinator() -> PrivacyPolicyWebNavigationCoordinator {
        PrivacyPolicyWebNavigationCoordinator(onFinishedLoading: onFinishedLoading, onClose: onClose)
    }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.navigationDelegate = context.coordinator
        webView.load(URLRequest(url: pageURL))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        context.coordinator.onFinishedLoading = onFinishedLoading
        context.coordinator.onClose = onClose
    }
}
