import SwiftUI

struct FramedAssetIllustrationView: View {
    let assetName: String
    var sideLength: CGFloat?
    var maxHeight: CGFloat?

    var body: some View {
        Image(assetName)
            .renderingMode(.original)
            .resizable()
            .scaledToFit()
            .frame(width: sideLength, height: sideLength)
            .frame(maxWidth: sideLength == nil ? .infinity : sideLength, maxHeight: maxHeight)
    }
}
