import SwiftUI

struct SleepNightHistoryScreen: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                let history = journalStore.sleepNightHistory()
                if history.isEmpty {
                    EmptyRegionMessageView(
                        illustrationAssetName: "DeepSleep",
                        messageText: "Logged nights will gather here."
                    )
                } else {
                    ForEach(history) { night in
                        VolumetricSurfaceCard {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(DisciplineJournalCalendarArithmetic.dayLabel(night.wokeUpAt))
                                    .font(TextStyleTypographyScale.sectionTitle())
                                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                Text(String(format: "%.1f hours, score %d", night.durationHours, night.restfulnessScore))
                                    .font(TextStyleTypographyScale.captionText())
                                    .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                                if !night.nightNotes.isEmpty {
                                    Text(night.nightNotes)
                                        .font(TextStyleTypographyScale.bodyText())
                                        .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
            .padding(.top, ScreenLayoutSpacingScale.regularGap)
            .padding(.bottom, ScreenLayoutSpacingScale.floatingTabBarClearance)
        }
        .navigationTitle("Sleep history")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                JournalNavigationBackButton { dismiss() }
            }
        }
        .disciplineScreenChrome()
    }
}
