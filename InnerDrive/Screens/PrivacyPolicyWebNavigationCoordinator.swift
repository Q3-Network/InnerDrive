import Foundation
import WebKit

final class PrivacyPolicyWebNavigationCoordinator: NSObject, WKNavigationDelegate {
    var onFinishedLoading: () -> Void
    var onClose: () -> Void

    init(onFinishedLoading: @escaping () -> Void, onClose: @escaping () -> Void) {
        self.onFinishedLoading = onFinishedLoading
        self.onClose = onClose
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction
    ) async -> WKNavigationActionPolicy {
        if navigationAction.request.url?.host == "localhost" {
            let close = onClose
            DispatchQueue.main.async {
                close()
            }
            return .cancel
        }
        return .allow
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        let finish = onFinishedLoading
        DispatchQueue.main.async {
            finish()
        }
    }
}
