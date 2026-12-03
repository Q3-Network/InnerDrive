import SwiftUI

struct WorkoutSessionHistoryScreen: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                let history = journalStore.completedWorkoutHistory()
                if history.isEmpty {
                    EmptyRegionMessageView(
                        illustrationAssetName: "PhysicalActivity",
                        messageText: "Completed sessions will gather here."
                    )
                } else {
                    ForEach(history) { session in
                        VolumetricSurfaceCard {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(session.sessionTitle)
                                    .font(TextStyleTypographyScale.sectionTitle())
                                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text("\(session.disciplineCategory.displayTitle), \(max(session.elapsedSeconds / 60, 1)) min")
                                    .font(TextStyleTypographyScale.captionText())
                                    .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                                if let completedAt = session.completedAt {
                                    Text(DisciplineJournalCalendarArithmetic.dayLabel(completedAt))
                                        .font(TextStyleTypographyScale.captionText())
                                        .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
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
        .navigationTitle("Training history")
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
