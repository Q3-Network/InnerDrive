import SwiftUI

struct LaunchSplashAtmosphereScreen: View {
    @State private var ringTrim: CGFloat = 0.04
    @State private var titleShown = false

    var body: some View {
        ZStack {
            Image("FuturisticAbstract")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .ignoresSafeArea()
            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .stroke(DisciplinePaletteColorTokens.frostCreamText.opacity(0.2), lineWidth: 10)
                    Circle()
                        .trim(from: 0, to: ringTrim)
                        .stroke(
                            DisciplinePaletteColorTokens.softGlowLilac,
                            style: StrokeStyle(lineWidth: 10, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                    Circle()
                        .stroke(DisciplinePaletteColorTokens.frostCreamText.opacity(0.4), lineWidth: 1.5)
                        .padding(16)
                }
                .frame(width: 168, height: 168)
                Text("Inner Drive")
                    .font(TextStyleTypographyScale.heroTitle())
                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .opacity(titleShown ? 1 : 0)
                Text("Training, sleep, and focus.")
                    .font(TextStyleTypographyScale.bodyText())
                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .opacity(titleShown ? 1 : 0)
            }
            .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeOut(duration: 1.1)) {
                ringTrim = 1
                titleShown = true
            }
        }
    }
}
