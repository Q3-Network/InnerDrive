import SwiftUI

struct DisciplineJourneyShellView: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore
    @State private var showsSplash = true
    @State private var didDismissSplash = false
    @State private var selectedTab: DisciplineJourneyTabDestination = .todayOverview
    @State private var presentedSheet: DisciplineJourneyPresentedSheet?

    var body: some View {
        Group {
            if showsSplash {
                LaunchSplashAtmosphereScreen()
            } else if !journalStore.snapshot.hasFinishedOnboardingJourney {
                OnboardingDisciplineJourneyScreen {
                    journalStore.markOnboardingJourneyFinished()
                }
            } else {
                journalTabs
            }
        }
        .onAppear(perform: scheduleSplashDismissal)
    }

    private var journalTabs: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .todayOverview:
                    TodayDisciplineOverviewScreen(selectedTab: $selectedTab, presentedSheet: $presentedSheet)
                case .trainingPlanner:
                    TrainingSessionPlannerScreen(presentedSheet: $presentedSheet)
                case .sleepJournal:
                    SleepNightJournalScreen(presentedSheet: $presentedSheet)
                case .focusTimer:
                    FocusIntervalTimerScreen()
                case .progressMilestones:
                    ProgressMilestoneOverviewScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .keyboardOverlapInset()
            FloatingDisciplineTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .sheet(item: $presentedSheet) { sheet in
            switch sheet {
            case .personalPreferences:
                PersonalPreferenceSettingsScreen()
            case .workoutEditor(let identifier):
                WorkoutSessionEditorSheet(
                    existingSession: identifier.flatMap { journalStore.workoutSession(identifier: $0) }
                )
            case .sleepEditor(let identifier):
                SleepNightEditorSheet(
                    existingNight: identifier.flatMap { journalStore.sleepNight(identifier: $0) }
                )
            }
        }
    }

    private func scheduleSplashDismissal() {
        guard !didDismissSplash else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.05) {
            didDismissSplash = true
            withAnimation(.easeInOut(duration: 0.25)) {
                showsSplash = false
            }
        }
    }
}
