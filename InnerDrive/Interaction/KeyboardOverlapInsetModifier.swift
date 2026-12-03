import SwiftUI
import UIKit

struct KeyboardOverlapInsetModifier: ViewModifier {
    @State private var overlapHeight: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear.frame(height: overlapHeight)
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { notification in
                guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
                let screenHeight = UIScreen.main.bounds.height
                let overlap = max(0, screenHeight - frame.minY)
                let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
                withAnimation(.easeOut(duration: duration)) {
                    overlapHeight = overlap
                }
            }
    }
}

extension View {
    func keyboardOverlapInset() -> some View {
        modifier(KeyboardOverlapInsetModifier())
    }
}
