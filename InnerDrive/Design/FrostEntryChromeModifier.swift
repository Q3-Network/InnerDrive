import SwiftUI

struct FrostEntryChromeModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(TextStyleTypographyScale.bodyText())
            .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: SurfaceCornerRadiusScale.surfaceCard, style: .continuous)
                    .fill(DisciplinePaletteColorTokens.deepNightNavy.opacity(0.55))
            )
            .clipShape(RoundedRectangle(cornerRadius: SurfaceCornerRadiusScale.surfaceCard, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SurfaceCornerRadiusScale.surfaceCard, style: .continuous)
                    .stroke(DisciplinePaletteColorTokens.softGlowLilac.opacity(0.7), lineWidth: 1.5)
            )
    }
}

extension View {
    func frostEntryChrome() -> some View {
        modifier(FrostEntryChromeModifier())
    }
}
