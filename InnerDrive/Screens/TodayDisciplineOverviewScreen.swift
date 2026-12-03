import SwiftUI

struct TodayDisciplineOverviewScreen: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore
    @Binding var selectedTab: DisciplineJourneyTabDestination
    @Binding var presentedSheet: DisciplineJourneyPresentedSheet?
    @FocusState private var isIntentionFocused: Bool

    var body: some View {
        let checklist = journalStore.todayChecklist()
        DisciplinePinnedHeaderColumn {
            DisciplineScreenHeaderBar(
                titleText: journalStore.greetingLine(),
                subtitleText: DisciplineJournalCalendarArithmetic.dayLabel(Date())
            ) {
                CircularAssetActionButton(assetName: "Settings", accessibilityName: "Settings") {
                    presentedSheet = .personalPreferences
                }
                .accessibilityIdentifier("settings.open")
            }
        } scrolling: {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: ScreenLayoutSpacingScale.regularGap) {
                        intentionCard(checklist: checklist)
                            .id("todayIntention")
                        checklistCard(checklist: checklist)
                        domainLedger
                    }
                    .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
                    .padding(.bottom, ScreenLayoutSpacingScale.floatingTabBarClearance)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: isIntentionFocused) { focused in
                    if focused {
                        withAnimation {
                            proxy.scrollTo("todayIntention", anchor: .center)
                        }
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .disciplineScreenChrome()
        .onAppear {
            journalStore.ensureTodayChecklistExists()
        }
    }

    private func intentionCard(checklist: DailyDisciplineChecklistEntry) -> some View {
        VolumetricSurfaceCard {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Today's intention")
                        .font(TextStyleTypographyScale.captionText())
                        .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
                    ZStack(alignment: .leading) {
                        if checklist.intentionText.isEmpty {
                            Text("What will you keep today?")
                                .font(TextStyleTypographyScale.bodyText())
                                .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                        }
                        TextField("", text: Binding(
                            get: { journalStore.todayChecklist().intentionText },
                            set: { journalStore.updateTodayIntention($0) }
                        ))
                        .focused($isIntentionFocused)
                        .font(TextStyleTypographyScale.bodyText())
                        .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                        .submitLabel(.done)
                        .accessibilityIdentifier("today.intention")
                    }
                }
                FramedAssetIllustrationView(assetName: "PersonalGrowth", sideLength: 72)
            }
        }
    }

    private func checklistCard(checklist: DailyDisciplineChecklistEntry) -> some View {
        VolumetricSurfaceCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeadingLabelView(titleText: "Keep the day")
                DailyChecklistToggleRow(
                    titleText: "Move",
                    assetName: "PhysicalActivity",
                    isCompleted: checklist.movementCompleted,
                    action: { journalStore.toggleTodayMovement() }
                )
                DailyChecklistToggleRow(
                    titleText: "Rest",
                    assetName: "DeepSleep",
                    isCompleted: checklist.restCompleted,
                    action: { journalStore.toggleTodayRest() }
                )
                DailyChecklistToggleRow(
                    titleText: "Focus",
                    assetName: "Concentration",
                    isCompleted: checklist.concentrationCompleted,
                    action: { journalStore.toggleTodayConcentration() }
                )
            }
        }
    }

    private var domainLedger: some View {
        VStack(spacing: 0) {
            ledgerRow(
                titleText: "Training",
                assetName: "PhysicalActivity",
                detailText: trainingDetail,
                actionTitle: journalStore.highlightedWorkout() == nil ? "Plan one" : "Open training"
            ) {
                if journalStore.highlightedWorkout() == nil {
                    presentedSheet = .workoutEditor(nil)
                } else {
                    selectedTab = .trainingPlanner
                }
            }
            ledgerRule
            ledgerRow(
                titleText: "Sleep",
                assetName: "DeepSleep",
                detailText: sleepDetail,
                actionTitle: "Log sleep"
            ) {
                presentedSheet = .sleepEditor(nil)
            }
            ledgerRule
            ledgerRow(
                titleText: "Focus",
                assetName: "Concentration",
                detailText: focusDetail,
                actionTitle: "Start a block"
            ) {
                selectedTab = .focusTimer
            }
        }
    }

    private var ledgerRule: some View {
        FadingOrbitRule()
            .padding(.leading, 64)
    }

    private var trainingDetail: String {
        if let session = journalStore.highlightedWorkout() {
            return "\(session.sessionTitle), \(session.plannedDurationMinutes) min"
        }
        return "No session planned for today."
    }

    private var sleepDetail: String {
        if let night = journalStore.latestSleepNight() {
            let hours = String(format: "%.1f", night.durationHours)
            return "\(hours) hours, woke \(DisciplineJournalCalendarArithmetic.timeLabel(night.wokeUpAt))"
        }
        return "No night logged yet."
    }

    private var focusDetail: String {
        if let block = journalStore.latestFocusInterval() {
            return "\(block.intentionPhrase), \(max(block.elapsedSeconds / 60, 1)) min"
        }
        return "No focus block yet."
    }

    private func ledgerRow(titleText: String, assetName: String, detailText: String, actionTitle: String, action: @escaping () -> Void) -> some View {
        HStack(alignment: .top, spacing: 12) {
            OrbitHaloMark(diameter: 52) {
                FramedAssetIllustrationView(assetName: assetName, sideLength: 34)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(titleText)
                    .font(TextStyleTypographyScale.sectionTitle())
                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                    .lineLimit(1)
                Text(detailText)
                    .font(TextStyleTypographyScale.captionText())
                    .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                    .fixedSize(horizontal: false, vertical: true)
                QuietTextActionButton(titleText: actionTitle, action: action)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 12)
    }
}
