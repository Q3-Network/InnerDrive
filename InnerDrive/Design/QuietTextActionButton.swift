import SwiftUI

struct QuietTextActionButton: View {
    let titleText: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(titleText)
                .font(TextStyleTypographyScale.captionText())
                .foregroundColor(DisciplinePaletteColorTokens.deepNightNavy)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(DisciplinePaletteColorTokens.frostCreamText))
                .overlay(Capsule().stroke(DisciplinePaletteColorTokens.softGlowLilac, lineWidth: 1.5))
        }
        .buttonStyle(PressedSurfaceButtonStyle())
    }
}
