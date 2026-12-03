import SwiftUI

struct NavigationStackBackgroundClearingBridge: UIViewRepresentable {
    func makeUIView(context: Context) -> NavigationStackBackgroundClearingView {
        let view = NavigationStackBackgroundClearingView()
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: NavigationStackBackgroundClearingView, context: Context) {
        uiView.clearOwningNavigationControllerBackground()
    }
}

final class NavigationStackBackgroundClearingView: UIView {
    override func didMoveToWindow() {
        super.didMoveToWindow()
        clearOwningNavigationControllerBackground()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        clearOwningNavigationControllerBackground()
    }

    func clearOwningNavigationControllerBackground() {
        var responder: UIResponder? = self
        while let current = responder {
            if let navigation = current as? UINavigationController {
                if navigation.view.backgroundColor != .clear {
                    navigation.view.backgroundColor = .clear
                }
            }
            responder = current.next
        }
    }
}
