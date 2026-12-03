import SwiftUI

struct PrimaryActionCapsuleButton: View {
    let titleText: String
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(titleText)
                .font(TextStyleTypographyScale.buttonLabel())
                .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 52)
                .background(
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    DisciplinePaletteColorTokens.violetActionBlue.opacity(isEnabled ? 1 : 0.35),
                                    DisciplinePaletteColorTokens.royalPanelBlue.opacity(isEnabled ? 1 : 0.35)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .overlay(
                    Capsule()
                        .stroke(DisciplinePaletteColorTokens.frostCreamText.opacity(isEnabled ? 0.45 : 0.16), lineWidth: 1)
                )
                .shadow(color: DisciplinePaletteColorTokens.softGlowLilac.opacity(isEnabled ? 0.35 : 0), radius: 10, x: 0, y: 4)
        }
        .buttonStyle(PressedSurfaceButtonStyle())
        .disabled(!isEnabled)
    }
}
