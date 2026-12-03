import SwiftUI

struct SleepWeekDurationChart: View {
    let bars: [DailySleepDurationBar]

    var body: some View {
        let peak = max(bars.map(\.hours).max() ?? 0, 1)
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(bars) { bar in
                VStack(spacing: 6) {
                    Text(bar.hours > 0 ? String(format: "%.0f", bar.hours) : "")
                        .font(TextStyleTypographyScale.captionText())
                        .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                        .lineLimit(1)
                        .frame(height: 12)
                    Capsule()
                        .fill(DisciplinePaletteColorTokens.softGlowLilac.opacity(bar.hours > 0 ? 0.9 : 0.25))
                        .frame(height: max(6, CGFloat(bar.hours / peak) * 72))
                    Text(DisciplineJournalCalendarArithmetic.weekdayLabel(bar.day))
                        .font(TextStyleTypographyScale.captionText())
                        .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 112)
    }
}
