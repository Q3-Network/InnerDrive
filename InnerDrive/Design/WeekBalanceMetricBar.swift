import SwiftUI

struct WeekBalanceMetricBar: View {
    let titleText: String
    let valueText: String
    let fraction: Double
    let assetName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                FramedAssetIllustrationView(assetName: assetName, sideLength: 22)
                Text(titleText)
                    .font(TextStyleTypographyScale.bodyText())
                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Text(valueText)
                    .font(TextStyleTypographyScale.captionText())
                    .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(DisciplinePaletteColorTokens.deepNightNavy.opacity(0.45))
                    Capsule()
                        .fill(DisciplinePaletteColorTokens.softGlowLilac)
                        .frame(width: max(8, proxy.size.width * min(1, max(0, fraction))))
                }
            }
            .frame(height: 8)
        }
    }
}
