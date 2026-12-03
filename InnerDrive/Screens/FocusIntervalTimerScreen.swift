import SwiftUI

struct FocusIntervalTimerScreen: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore
    @State private var showsHistory = false
    @FocusState private var isIntentionFocused: Bool
    private let minuteChoices = [15, 25, 45, 60]

    var body: some View {
        NavigationStack {
            DisciplinePinnedHeaderColumn {
                DisciplineScreenHeaderBar(titleText: "Focus", subtitleText: "One block at a time") {
                    CircularAssetActionButton(assetName: "History", accessibilityName: "History") {
                        showsHistory = true
                    }
                }
            } scrolling: {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: ScreenLayoutSpacingScale.regularGap) {
                        timerCard
                        intentionCard
                            .id("focusIntention")
                        durationCard
                        recentCard
                    }
                    .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
                    .padding(.bottom, ScreenLayoutSpacingScale.floatingTabBarClearance)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: isIntentionFocused) { focused in
                    if focused {
                        withAnimation { proxy.scrollTo("focusIntention", anchor: .center) }
                    }
                }
            }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showsHistory) {
                FocusIntervalHistoryScreen()
            }
            .disciplineScreenChrome()
        }
    }

    private var timerCard: some View {
        let plannedSeconds = max(journalStore.snapshot.focusPlannedMinutes * 60, 1)
        let remainingSeconds = journalStore.focusRemainingSeconds(at: journalStore.displayClock)
        let fraction = min(1, max(0, CGFloat(remainingSeconds) / CGFloat(plannedSeconds)))
        return VStack(spacing: 16) {
            FramedAssetIllustrationView(assetName: "Concentration", maxHeight: 88)
            ZStack {
                Circle()
                    .stroke(DisciplinePaletteColorTokens.frostCreamText.opacity(0.16), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: fraction)
                    .stroke(
                        DisciplinePaletteColorTokens.softGlowLilac,
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 4) {
                    Text(DisciplineJournalCalendarArithmetic.clockLabel(seconds: remainingSeconds))
                        .font(TextStyleTypographyScale.timerDigits())
                        .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Text("\(journalStore.snapshot.focusPlannedMinutes) min planned")
                        .font(TextStyleTypographyScale.captionText())
                        .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                }
            }
            .frame(width: 230, height: 230)
            .frame(maxWidth: .infinity)
            controls
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private var intentionCard: some View {
        VolumetricSurfaceCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Intention")
                    .font(TextStyleTypographyScale.captionText())
                    .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
                ZStack(alignment: .leading) {
                    if journalStore.snapshot.focusIntentionPhrase.isEmpty {
                        Text("What is this block for?")
                            .font(TextStyleTypographyScale.bodyText())
                            .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                    }
                    TextField("", text: Binding(
                        get: { journalStore.snapshot.focusIntentionPhrase },
                        set: { journalStore.updateFocusIntentionPhrase($0) }
                    ))
                    .focused($isIntentionFocused)
                    .font(TextStyleTypographyScale.bodyText())
                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                    .submitLabel(.done)
                    .accessibilityIdentifier("focus.intention")
                }
                if journalStore.snapshot.focusIntentionPhrase.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("Write an intention to begin.")
                        .font(TextStyleTypographyScale.captionText())
                        .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
                }
            }
        }
    }

    private var durationCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Length")
                .font(TextStyleTypographyScale.captionText())
                .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
            EdgeBleedHorizontalChipScroller {
                ForEach(minuteChoices, id: \.self) { minutes in
                    SelectableDisciplineFilterChip(
                        titleText: "\(minutes) min",
                        isSelected: journalStore.snapshot.focusPlannedMinutes == minutes,
                        action: { journalStore.updateFocusPlannedMinutes(minutes) }
                    )
                }
            }
        }
    }

    private var controls: some View {
        let phraseReady = !journalStore.snapshot.focusIntentionPhrase.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let isRunning = journalStore.snapshot.focusRunningSince != nil
        let hasBlock = isRunning || journalStore.snapshot.focusAccumulatedSeconds > 0
        return HStack {
            Spacer(minLength: 0)
            if isRunning {
                CircularAssetActionButton(assetName: "Pause", accessibilityName: "Pause") {
                    journalStore.pauseFocusInterval()
                }
            } else {
                CircularAssetActionButton(assetName: "Play", accessibilityName: "Play") {
                    _ = journalStore.beginFocusInterval()
                }
                .disabled(!phraseReady)
                .opacity(phraseReady ? 1 : 0.4)
                .accessibilityIdentifier("focus.play")
            }
            if hasBlock {
                CircularAssetActionButton(assetName: "Stop", accessibilityName: "Stop") {
                    journalStore.finishFocusInterval(shouldSave: true)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var recentCard: some View {
        VolumetricSurfaceCard {
            VStack(alignment: .leading, spacing: 8) {
                SectionHeadingLabelView(titleText: "Recent")
                let recent = Array(journalStore.focusIntervalHistory().prefix(3))
                if recent.isEmpty {
                    Text("Finished blocks will show up here.")
                        .font(TextStyleTypographyScale.bodyText())
                        .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    ForEach(recent) { block in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(block.intentionPhrase)
                                .font(TextStyleTypographyScale.bodyText())
                                .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                                .lineLimit(2)
                            Text("\(max(block.elapsedSeconds / 60, 1)) min, \(DisciplineJournalCalendarArithmetic.dayLabel(block.startedAt))")
                                .font(TextStyleTypographyScale.captionText())
                                .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                }
            }
        }
    }
}
