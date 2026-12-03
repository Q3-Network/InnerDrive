import SwiftUI

struct RestfulnessScorePicker: View {
    @Binding var restfulnessScore: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Restfulness")
                .font(TextStyleTypographyScale.captionText())
                .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
            EdgeBleedHorizontalChipScroller {
                ForEach(1 ... 5, id: \.self) { score in
                    SelectableDisciplineFilterChip(
                        titleText: "\(score)",
                        isSelected: restfulnessScore == score,
                        action: { restfulnessScore = score }
                    )
                }
            }
        }
    }
}
