import SwiftUI

struct SelectableDisciplineFilterChip: View {
    let titleText: String
    var assetName: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let assetName {
                    FramedAssetIllustrationView(assetName: assetName, sideLength: 16)
                }
                Text(titleText)
                    .font(TextStyleTypographyScale.captionText())
                    .lineLimit(1)
            }
            .foregroundColor(isSelected ? DisciplinePaletteColorTokens.deepNightNavy : DisciplinePaletteColorTokens.frostCreamText)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? DisciplinePaletteColorTokens.frostCreamText : Color.clear)
            )
            .overlay(
                Capsule()
                    .stroke(
                        isSelected ? DisciplinePaletteColorTokens.softGlowLilac : DisciplinePaletteColorTokens.frostCreamText.opacity(0.7),
                        lineWidth: 1.5
                    )
            )
        }
        .buttonStyle(PressedSurfaceButtonStyle())
    }
}
