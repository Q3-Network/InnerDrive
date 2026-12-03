import SwiftUI

struct OrbitCrescentStroke: Shape {
    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width * 0.7, max(rect.height * 0.85, 36))
        let center = CGPoint(x: rect.maxX + radius * 0.22, y: rect.minY + radius * 0.08)
        var path = Path()
        path.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(110),
            endAngle: .degrees(200),
            clockwise: false
        )
        return path
    }
}

struct OrbitLensPlate: View {
    var cornerRadius: CGFloat = SurfaceCornerRadiusScale.surfaceCard

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            DisciplinePaletteColorTokens.royalPanelBlue.opacity(0.82),
                            DisciplinePaletteColorTokens.midnightCardBlue.opacity(0.92),
                            DisciplinePaletteColorTokens.deepNightNavy.opacity(0.94)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            OrbitCrescentStroke()
                .stroke(
                    DisciplinePaletteColorTokens.frostCreamText.opacity(0.7),
                    style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
                )
                .padding(.horizontal, 6)
                .padding(.vertical, 8)
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(DisciplinePaletteColorTokens.frostCreamText.opacity(0.24), lineWidth: 1)
        )
    }
}

struct OrbitHaloMark<Content: View>: View {
    var diameter: CGFloat
    var isLit: Bool = true
    private let content: Content

    init(diameter: CGFloat, isLit: Bool = true, @ViewBuilder content: () -> Content) {
        self.diameter = diameter
        self.isLit = isLit
        self.content = content()
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(DisciplinePaletteColorTokens.softGlowLilac.opacity(isLit ? 0.9 : 0.28), lineWidth: 1.5)
            Circle()
                .stroke(DisciplinePaletteColorTokens.frostCreamText.opacity(isLit ? 0.22 : 0.1), lineWidth: 5)
                .padding(5)
            content
        }
        .frame(width: diameter, height: diameter)
    }
}

struct FadingOrbitRule: View {
    var body: some View {
        Capsule()
            .fill(
                LinearGradient(
                    colors: [
                        Color.clear,
                        DisciplinePaletteColorTokens.frostCreamText.opacity(0.55),
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 2)
    }
}

struct VolumetricSurfaceCard<Content: View>: View {
    @ViewBuilder var content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(ScreenLayoutSpacingScale.regularGap)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(OrbitLensPlate())
            .shadow(color: DisciplinePaletteColorTokens.softGlowLilac.opacity(0.22), radius: 16, x: 0, y: 8)
    }
}
