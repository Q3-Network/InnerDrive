import SwiftUI

struct CircularAssetActionButton: View {
    let assetName: String
    let accessibilityName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HeaderAssetActionPlate(assetName: assetName, sideLength: 20)
        }
        .buttonStyle(PressedSurfaceButtonStyle())
        .accessibilityLabel(accessibilityName)
    }
}

struct HeaderAssetActionPlate: View {
    let assetName: String
    var sideLength: CGFloat = 20

    var body: some View {
        FramedAssetIllustrationView(assetName: assetName, sideLength: sideLength)
            .frame(width: 44, height: 44)
            .background(Circle().fill(DisciplinePaletteColorTokens.frostCreamText))
            .overlay(Circle().stroke(DisciplinePaletteColorTokens.softGlowLilac, lineWidth: 2))
    }
}
