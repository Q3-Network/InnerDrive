import SwiftUI

struct DurationMinutesStepperRow: View {
    let titleText: String
    @Binding var minutes: Int

    var body: some View {
        Stepper(value: $minutes, in: 10 ... 180, step: 5) {
            VStack(alignment: .leading, spacing: 2) {
                Text(titleText)
                    .font(TextStyleTypographyScale.captionText())
                    .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                Text("\(minutes) min")
                    .font(TextStyleTypographyScale.bodyText())
                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
            }
        }
        .tint(DisciplinePaletteColorTokens.softGlowLilac)
    }
}
