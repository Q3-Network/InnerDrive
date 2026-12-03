import SwiftUI

struct ProgressMilestoneOverviewScreen: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore

    var body: some View {
        let balance = journalStore.weeklyBalance()
        DisciplinePinnedHeaderColumn {
            DisciplineScreenHeaderBar(titleText: "Progress", subtitleText: nil) {
                FramedAssetIllustrationView(assetName: "PersonalGrowth", sideLength: 56)
            }
        } scrolling: {
            ScrollView {
                VStack(alignment: .leading, spacing: ScreenLayoutSpacingScale.regularGap) {
                VolumetricSurfaceCard {
                    VStack(alignment: .leading, spacing: 16) {
                        WeekBalanceMetricBar(
                            titleText: "Training",
                            valueText: "\(balance.trainingMinutes) min",
                            fraction: Double(balance.trainingMinutes) / 150.0,
                            assetName: "PhysicalActivity"
                        )
                        WeekBalanceMetricBar(
                            titleText: "Sleep",
                            valueText: String(format: "%.1f h", balance.sleepHours),
                            fraction: balance.sleepHours / 49.0,
                            assetName: "DeepSleep"
                        )
                        WeekBalanceMetricBar(
                            titleText: "Focus",
                            valueText: "\(balance.focusMinutes) min",
                            fraction: Double(balance.focusMinutes) / 120.0,
                            assetName: "Concentration"
                        )
                    }
                }
                SectionHeadingLabelView(titleText: "Milestones")
                VStack(spacing: 0) {
                    ForEach(journalStore.achievementMilestones()) { milestone in
                        AchievementMilestoneCard(milestone: milestone)
                        FadingOrbitRule()
                    }
                }
            }
            .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
            .padding(.bottom, ScreenLayoutSpacingScale.floatingTabBarClearance)
            }
        }
        .navigationBarHidden(true)
        .disciplineScreenChrome()
    }
}
