import SwiftUI

struct DisciplineScreenHeaderBar<Trailing: View>: View {
    let titleText: String
    var subtitleText: String?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                if let subtitleText {
                    Text(subtitleText)
                        .font(TextStyleTypographyScale.captionText())
                        .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Text(titleText)
                    .font(TextStyleTypographyScale.screenTitle())
                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 8)
            trailing
        }
    }
}
