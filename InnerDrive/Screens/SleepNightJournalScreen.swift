import SwiftUI

struct SleepNightJournalScreen: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore
    @Binding var presentedSheet: DisciplineJourneyPresentedSheet?
    @State private var showsHistory = false
    @State private var pendingDeleteIdentifier: UUID?

    var body: some View {
        NavigationStack {
            DisciplinePinnedHeaderColumn {
                DisciplineScreenHeaderBar(titleText: "Sleep", subtitleText: "Nights you kept") {
                    HStack(spacing: 8) {
                        CircularAssetActionButton(assetName: "History", accessibilityName: "History") {
                            showsHistory = true
                        }
                        CircularAssetActionButton(assetName: "Add", accessibilityName: "Log sleep") {
                            presentedSheet = .sleepEditor(nil)
                        }
                        .accessibilityIdentifier("sleep.add")
                    }
                }
            } scrolling: {
                ScrollView {
                    VStack(alignment: .leading, spacing: ScreenLayoutSpacingScale.regularGap) {
                    latestCard
                    VolumetricSurfaceCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeadingLabelView(titleText: "This week")
                            SleepWeekDurationChart(bars: journalStore.recentSleepBars())
                        }
                    }
                    SectionHeadingLabelView(titleText: "Recent nights")
                    let nights = Array(journalStore.sleepNightHistory().prefix(4))
                    if nights.isEmpty {
                        EmptyRegionMessageView(
                            illustrationAssetName: "DeepSleep",
                            messageText: "Your nights will appear here after the first log."
                        )
                    } else {
                        ForEach(nights) { night in
                            nightRow(night)
                        }
                    }
                }
                .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
                .padding(.bottom, ScreenLayoutSpacingScale.floatingTabBarClearance)
            }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showsHistory) {
                SleepNightHistoryScreen()
            }
            .confirmationDialog(
                "Delete this night?",
                isPresented: Binding(
                    get: { pendingDeleteIdentifier != nil },
                    set: { if !$0 { pendingDeleteIdentifier = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let identifier = pendingDeleteIdentifier {
                        journalStore.deleteSleepNight(identifier: identifier)
                    }
                    pendingDeleteIdentifier = nil
                }
                Button("Cancel", role: .cancel) { pendingDeleteIdentifier = nil }
            }
            .disciplineScreenChrome()
        }
    }

    private var latestCard: some View {
        VolumetricSurfaceCard {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Latest night")
                        .font(TextStyleTypographyScale.captionText())
                        .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
                    if let night = journalStore.latestSleepNight() {
                        Text(String(format: "%.1f hours", night.durationHours))
                            .font(TextStyleTypographyScale.screenTitle())
                            .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Text("Restfulness \(night.restfulnessScore) of 5")
                            .font(TextStyleTypographyScale.captionText())
                            .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                    } else {
                        Text("Nothing logged yet")
                            .font(TextStyleTypographyScale.bodyText())
                            .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                    }
                }
                Spacer(minLength: 0)
                FramedAssetIllustrationView(assetName: "DeepSleep", sideLength: 72)
            }
        }
    }

    private func nightRow(_ night: LoggedSleepNightEntry) -> some View {
        VolumetricSurfaceCard {
            HStack(alignment: .top, spacing: 12) {
                FramedAssetIllustrationView(assetName: "Calendar", sideLength: 22)
                VStack(alignment: .leading, spacing: 4) {
                    Text(DisciplineJournalCalendarArithmetic.dayLabel(night.wokeUpAt))
                        .font(TextStyleTypographyScale.bodyText())
                        .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(String(format: "%.1f h, score %d", night.durationHours, night.restfulnessScore))
                        .font(TextStyleTypographyScale.captionText())
                        .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                    if !night.nightNotes.isEmpty {
                        Text(night.nightNotes)
                            .font(TextStyleTypographyScale.captionText())
                            .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
                CircularAssetActionButton(assetName: "Edit", accessibilityName: "Edit") {
                    presentedSheet = .sleepEditor(night.identifier)
                }
                CircularAssetActionButton(assetName: "Delete", accessibilityName: "Delete") {
                    pendingDeleteIdentifier = night.identifier
                }
            }
        }
    }
}
