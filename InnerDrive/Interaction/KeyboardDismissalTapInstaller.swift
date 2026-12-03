import SwiftUI
import UIKit

final class KeyboardDismissalTapInstaller: NSObject, UIGestureRecognizerDelegate {
    static let shared = KeyboardDismissalTapInstaller()
    private let recognizerName = "DisciplineKeyboardDismissalTap"

    func installOnKeyWindow() {
        DispatchQueue.main.async {
            guard let window = Self.activeKeyWindow() else { return }
            window.backgroundColor = UIColor(red: 17.0 / 255.0, green: 29.0 / 255.0, blue: 73.0 / 255.0, alpha: 1)
            if window.gestureRecognizers?.contains(where: { $0.name == self.recognizerName }) == true {
                return
            }
            let tap = UITapGestureRecognizer(target: self, action: #selector(self.endEditingFromOutsideTap))
            tap.name = self.recognizerName
            tap.cancelsTouchesInView = false
            tap.delegate = self
            window.addGestureRecognizer(tap)
        }
    }

    @objc nonisolated func endEditingFromOutsideTap() {
        Task { @MainActor in
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }

    nonisolated func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        true
    }

    nonisolated func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        MainActor.assumeIsolated {
            var current = touch.view
            while let view = current {
                if view is UITextField || view is UITextView {
                    return false
                }
                current = view.superview
            }
            return true
        }
    }

    private static func activeKeyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
    }
}
