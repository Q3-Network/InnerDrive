import SwiftUI

struct WinterAtmosphereBackdropView: View {
    var body: some View {
        ZStack {
            Image("FuturisticAbstract")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
            FramedAssetIllustrationView(assetName: "Snowflake", sideLength: 16)
                .opacity(0.3)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(.leading, 18)
                .padding(.top, 2)
            FramedAssetIllustrationView(assetName: "SnowParticles", sideLength: 16)
                .opacity(0.28)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.top, 2)
                .padding(.trailing, 72)
            FramedAssetIllustrationView(assetName: "Frost", sideLength: 72)
                .opacity(0.08)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(.bottom, 108)
                .padding(.trailing, 4)
            FramedAssetIllustrationView(assetName: "IceCrystals", sideLength: 36)
                .opacity(0.1)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                .padding(.leading, 4)
                .padding(.bottom, 108)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
