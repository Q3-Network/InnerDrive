import SwiftUI

struct TrainingSessionPlannerScreen: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore
    @Binding var presentedSheet: DisciplineJourneyPresentedSheet?
    @State private var selectedFilter: TrainingSessionFilterChoice = .everySession
    @State private var showsHistory = false
    @State private var pendingDeleteIdentifier: UUID?

    var body: some View {
        NavigationStack {
            DisciplinePinnedHeaderColumn {
                DisciplineScreenHeaderBar(titleText: "Training", subtitleText: "Plan and finish") {
                    HStack(spacing: 8) {
                        CircularAssetActionButton(assetName: "History", accessibilityName: "History") {
                            showsHistory = true
                        }
                        CircularAssetActionButton(assetName: "Add", accessibilityName: "Add session") {
                            presentedSheet = .workoutEditor(nil)
                        }
                        .accessibilityIdentifier("workout.add")
                    }
                }
            } scrolling: {
                ScrollView {
                    VStack(alignment: .leading, spacing: ScreenLayoutSpacingScale.regularGap) {
                    if let active = activeSession {
                        activeBanner(active)
                    }
                    SectionHeadingLabelView(titleText: "Sessions")
                    EdgeBleedHorizontalChipScroller {
                        ForEach(TrainingSessionFilterChoice.allCases) { filter in
                            SelectableDisciplineFilterChip(
                                titleText: filter.displayTitle,
                                assetName: filter.assetName,
                                isSelected: selectedFilter == filter,
                                action: { selectedFilter = filter }
                            )
                        }
                    }
                    let sessions = journalStore.workouts(matching: selectedFilter)
                    if sessions.isEmpty {
                        EmptyRegionMessageView(
                            illustrationAssetName: "PhysicalActivity",
                            messageText: "No sessions in this view yet. Add one when you are ready."
                        )
                    } else {
                        ForEach(sessions) { session in
                            row(session)
                        }
                    }
                }
                .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
                .padding(.bottom, ScreenLayoutSpacingScale.floatingTabBarClearance)
            }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showsHistory) {
                WorkoutSessionHistoryScreen()
            }
            .confirmationDialog(
                "Delete this session?",
                isPresented: Binding(
                    get: { pendingDeleteIdentifier != nil },
                    set: { if !$0 { pendingDeleteIdentifier = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let identifier = pendingDeleteIdentifier {
                        journalStore.deleteWorkoutSession(identifier: identifier)
                    }
                    pendingDeleteIdentifier = nil
                }
                Button("Cancel", role: .cancel) {
                    pendingDeleteIdentifier = nil
                }
            }
            .disciplineScreenChrome()
        }
    }

    private var activeSession: PlannedWorkoutSessionEntry? {
        guard let identifier = journalStore.snapshot.activeWorkoutIdentifier else { return nil }
        return journalStore.workoutSession(identifier: identifier)
    }

    private func activeBanner(_ session: PlannedWorkoutSessionEntry) -> some View {
        VolumetricSurfaceCard {
            VStack(alignment: .leading, spacing: 6) {
                Text("In progress")
                    .font(TextStyleTypographyScale.captionText())
                    .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
                Text(session.sessionTitle)
                    .font(TextStyleTypographyScale.sectionTitle())
                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                    .fixedSize(horizontal: false, vertical: true)
                Text(DisciplineJournalCalendarArithmetic.clockLabel(seconds: journalStore.workoutElapsedSeconds(at: journalStore.displayClock)))
                    .font(TextStyleTypographyScale.screenTitle())
                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
    }

    private func row(_ session: PlannedWorkoutSessionEntry) -> some View {
        let isActive = journalStore.snapshot.activeWorkoutIdentifier == session.identifier
        return WorkoutSessionSummaryRow(
            session: session,
            isActive: isActive,
            isRunning: isActive && journalStore.snapshot.workoutRunningSince != nil,
            elapsedSeconds: isActive ? journalStore.workoutElapsedSeconds(at: journalStore.displayClock) : session.elapsedSeconds,
            onToggleFavorite: { journalStore.toggleWorkoutFavorite(identifier: session.identifier) },
            onEdit: { presentedSheet = .workoutEditor(session.identifier) },
            onPlay: { journalStore.beginWorkoutTimer(identifier: session.identifier) },
            onPause: { journalStore.pauseWorkoutTimer() },
            onStop: { journalStore.stopWorkoutTimer() },
            onComplete: { journalStore.markWorkoutSessionCompleted(identifier: session.identifier) },
            onDelete: { pendingDeleteIdentifier = session.identifier }
        )
    }
}
