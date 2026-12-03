import SwiftUI

struct EmptyRegionMessageView: View {
    let illustrationAssetName: String
    let messageText: String

    var body: some View {
        VStack(spacing: ScreenLayoutSpacingScale.compactGap) {
            OrbitHaloMark(diameter: 120) {
                FramedAssetIllustrationView(assetName: illustrationAssetName, maxHeight: 84)
            }
            Text(messageText)
                .font(TextStyleTypographyScale.bodyText())
                .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, ScreenLayoutSpacingScale.regularGap)
    }
}
