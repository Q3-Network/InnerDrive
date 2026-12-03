import SwiftUI

struct FloatingDisciplineTabBar: View {
    @Binding var selectedTab: DisciplineJourneyTabDestination

    var body: some View {
        HStack(spacing: 0) {
            ForEach(DisciplineJourneyTabDestination.allCases) { destination in
                Button {
                    selectedTab = destination
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            if selectedTab == destination {
                                Circle()
                                    .fill(DisciplinePaletteColorTokens.frostCreamText)
                                    .frame(width: 36, height: 36)
                                Circle()
                                    .stroke(DisciplinePaletteColorTokens.softGlowLilac, lineWidth: 2)
                                    .frame(width: 36, height: 36)
                            }
                            FramedAssetIllustrationView(assetName: destination.assetName, sideLength: 20)
                                .opacity(selectedTab == destination ? 1 : 0.55)
                        }
                        .frame(height: 36)
                        Text(destination.titleText)
                            .font(TextStyleTypographyScale.captionText())
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .foregroundColor(
                                selectedTab == destination
                                    ? DisciplinePaletteColorTokens.frostCreamText
                                    : DisciplinePaletteColorTokens.mutedFrostText
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(PressedSurfaceButtonStyle())
                .accessibilityIdentifier("tab.\(destination.rawValue)")
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(DisciplinePaletteColorTokens.deepNightNavy.opacity(0.82))
        )
        .overlay(
            Capsule()
                .stroke(DisciplinePaletteColorTokens.frostCreamText.opacity(0.28), lineWidth: 1)
        )
        .shadow(color: DisciplinePaletteColorTokens.softGlowLilac.opacity(0.28), radius: 14, x: 0, y: 6)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}
