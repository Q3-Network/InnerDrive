import SwiftUI

struct DailyChecklistToggleRow: View {
    let titleText: String
    let assetName: String
    let isCompleted: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                FramedAssetIllustrationView(assetName: assetName, sideLength: 28)
                Text(titleText)
                    .font(TextStyleTypographyScale.bodyText())
                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 8)
                ZStack {
                    Circle()
                        .stroke(DisciplinePaletteColorTokens.softGlowLilac, lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                    if isCompleted {
                        Circle()
                            .fill(DisciplinePaletteColorTokens.softGlowLilac)
                            .frame(width: 22, height: 22)
                        Circle()
                            .fill(DisciplinePaletteColorTokens.frostCreamText)
                            .frame(width: 8, height: 8)
                    }
                }
            }
        }
        .buttonStyle(PressedSurfaceButtonStyle())
    }
}
