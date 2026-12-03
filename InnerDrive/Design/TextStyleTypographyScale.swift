import SwiftUI

enum TextStyleTypographyScale {
    static let fellFaceName = "IM_FELL_Double_Pica_SC"

    static func heroTitle() -> Font { fell(42) }
    static func screenTitle() -> Font { fell(34) }
    static func sectionTitle() -> Font { fell(22) }
    static func bodyText() -> Font { fell(17) }
    static func buttonLabel() -> Font { fell(18) }
    static func captionText() -> Font { fell(13) }
    static func timerDigits() -> Font { fell(58) }

    private static func fell(_ size: CGFloat) -> Font {
        .custom(fellFaceName, size: size)
    }
}
