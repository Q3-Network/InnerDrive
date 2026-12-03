import SwiftUI

struct DisciplineScreenChromeModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(WinterAtmosphereBackdropView())
            .background(NavigationStackBackgroundClearingBridge())
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(.hidden, for: .navigationBar)
    }
}

extension View {
    func disciplineScreenChrome() -> some View {
        modifier(DisciplineScreenChromeModifier())
    }
}
