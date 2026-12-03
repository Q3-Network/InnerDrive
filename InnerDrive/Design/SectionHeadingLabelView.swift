import SwiftUI

struct SectionHeadingLabelView: View {
    let titleText: String

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .stroke(DisciplinePaletteColorTokens.softGlowLilac, lineWidth: 1.5)
                .frame(width: 10, height: 10)
            Text(titleText)
                .font(TextStyleTypographyScale.sectionTitle())
                .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
