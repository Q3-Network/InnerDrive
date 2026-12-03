import SwiftUI

struct AchievementMilestoneCard: View {
    let milestone: AchievementMilestoneDefinition

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            OrbitHaloMark(diameter: 76, isLit: milestone.isUnlocked) {
                FramedAssetIllustrationView(assetName: milestone.assetName, sideLength: 52)
                    .opacity(milestone.isUnlocked ? 1 : 0.38)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(milestone.titleText)
                    .font(TextStyleTypographyScale.sectionTitle())
                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Text(milestone.detailText)
                    .font(TextStyleTypographyScale.captionText())
                    .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 14)
        .opacity(milestone.isUnlocked ? 1 : 0.72)
    }
}
