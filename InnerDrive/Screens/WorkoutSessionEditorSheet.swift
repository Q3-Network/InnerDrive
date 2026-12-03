import SwiftUI

struct WorkoutSessionEditorSheet: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore
    @Environment(\.dismiss) private var dismiss

    private let existingIdentifier: UUID?
    private let baselineSignature: String
    private let preservedCompletedAt: Date?
    private let preservedElapsedSeconds: Int
    private let earliestScheduledDay: Date

    @State private var sessionTitle: String
    @State private var disciplineCategory: WorkoutDisciplineCategory
    @State private var plannedDurationMinutes: Int
    @State private var scheduledDay: Date
    @State private var sessionNotes: String
    @State private var isMarkedFavorite: Bool
    @State private var isCommitting = false
    @State private var showsDiscardConfirmation = false
    @FocusState private var isTitleFocused: Bool

    init(existingSession: PlannedWorkoutSessionEntry?) {
        existingIdentifier = existingSession?.identifier
        let title = existingSession?.sessionTitle ?? ""
        let category = existingSession?.disciplineCategory ?? .strengthTraining
        let minutes = existingSession?.plannedDurationMinutes ?? 30
        let day = existingSession?.scheduledDay ?? Date()
        let notes = existingSession?.sessionNotes ?? ""
        let favorite = existingSession?.isMarkedFavorite ?? false
        preservedCompletedAt = existingSession?.completedAt
        preservedElapsedSeconds = existingSession?.elapsedSeconds ?? 0
        let today = DisciplineJournalCalendarArithmetic.startOfDay(Date())
        if existingSession?.completedAt != nil {
            earliestScheduledDay = min(today, DisciplineJournalCalendarArithmetic.startOfDay(day))
        } else {
            earliestScheduledDay = today
        }
        _sessionTitle = State(initialValue: title)
        _disciplineCategory = State(initialValue: category)
        _plannedDurationMinutes = State(initialValue: minutes)
        _scheduledDay = State(initialValue: day)
        _sessionNotes = State(initialValue: notes)
        _isMarkedFavorite = State(initialValue: favorite)
        baselineSignature = Self.signature(title: title, category: category, minutes: minutes, day: day, notes: notes, favorite: favorite)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ZStack(alignment: .leading) {
                        if sessionTitle.isEmpty {
                            Text("Session title")
                                .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                        }
                        TextField("", text: $sessionTitle)
                            .focused($isTitleFocused)
                            .onChange(of: sessionTitle) { value in
                                if value.count > 60 { sessionTitle = String(value.prefix(60)) }
                            }
                    }
                    .frostEntryChrome()
                    if sessionTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("A title is required.")
                            .font(TextStyleTypographyScale.captionText())
                            .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
                    }
                    Text("Category")
                        .font(TextStyleTypographyScale.captionText())
                        .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                    EdgeBleedHorizontalChipScroller {
                        ForEach(WorkoutDisciplineCategory.allCases) { category in
                            SelectableDisciplineFilterChip(
                                titleText: category.displayTitle,
                                assetName: category.assetName,
                                isSelected: disciplineCategory == category,
                                action: { disciplineCategory = category }
                            )
                        }
                    }
                    DurationMinutesStepperRow(titleText: "Planned length", minutes: $plannedDurationMinutes)
                    HStack {
                        Text("Day")
                            .font(TextStyleTypographyScale.bodyText())
                            .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                        Spacer()
                        DatePicker(
                            "Day",
                            selection: $scheduledDay,
                            in: minimumScheduledDay...,
                            displayedComponents: .date
                        )
                        .labelsHidden()
                        .tint(DisciplinePaletteColorTokens.softGlowLilac)
                    }
                    TextField("Notes", text: $sessionNotes, axis: .vertical)
                        .lineLimit(3 ... 5)
                        .frostEntryChrome()
                        .onChange(of: sessionNotes) { value in
                            if value.count > 280 { sessionNotes = String(value.prefix(280)) }
                        }
                    Button {
                        isMarkedFavorite.toggle()
                    } label: {
                        HStack(spacing: 8) {
                            FramedAssetIllustrationView(assetName: "Favorite", sideLength: 18)
                                .opacity(isMarkedFavorite ? 1 : 0.45)
                            Text(isMarkedFavorite ? "Marked as favorite" : "Mark as favorite")
                                .font(TextStyleTypographyScale.bodyText())
                                .foregroundColor(
                                    isMarkedFavorite
                                        ? DisciplinePaletteColorTokens.deepNightNavy
                                        : DisciplinePaletteColorTokens.frostCreamText
                                )
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            Capsule().fill(isMarkedFavorite ? DisciplinePaletteColorTokens.frostCreamText : Color.clear)
                        )
                        .overlay(
                            Capsule().stroke(
                                isMarkedFavorite
                                    ? DisciplinePaletteColorTokens.softGlowLilac
                                    : DisciplinePaletteColorTokens.frostCreamText.opacity(0.7),
                                lineWidth: 1.5
                            )
                        )
                    }
                    .buttonStyle(PressedSurfaceButtonStyle())
                }
                .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
                .padding(.top, ScreenLayoutSpacingScale.regularGap)
                .padding(.bottom, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(existingIdentifier == nil ? "New session" : "Edit session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: attemptClose) {
                        HeaderAssetActionPlate(assetName: "Close", sideLength: 20)
                    }
                    .accessibilityLabel("Close")
                }
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryActionCapsuleButton(titleText: "Save session", isEnabled: canSave && !isCommitting, action: saveSession)
                    .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
                    .padding(.vertical, 10)
                    .background(DisciplinePaletteColorTokens.deepNightNavy.opacity(0.94))
            }
            .alert("Discard this session?", isPresented: $showsDiscardConfirmation) {
                Button("Keep editing", role: .cancel) {}
                Button("Discard", role: .destructive) { dismiss() }
            } message: {
                Text("The changes you typed will not be saved.")
            }
            .disciplineScreenChrome()
        }
        .interactiveDismissDisabled(isDirty)
        .presentationDragIndicator(.visible)
    }

    private var minimumScheduledDay: Date {
        earliestScheduledDay
    }

    private var canSave: Bool {
        !sessionTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && (10 ... 180).contains(plannedDurationMinutes)
    }

    private var isDirty: Bool {
        Self.signature(
            title: sessionTitle,
            category: disciplineCategory,
            minutes: plannedDurationMinutes,
            day: scheduledDay,
            notes: sessionNotes,
            favorite: isMarkedFavorite
        ) != baselineSignature
    }

    private func attemptClose() {
        if isDirty {
            showsDiscardConfirmation = true
        } else {
            dismiss()
        }
    }

    private func saveSession() {
        guard canSave, !isCommitting else { return }
        isCommitting = true
        let entry = PlannedWorkoutSessionEntry(
            identifier: existingIdentifier ?? UUID(),
            sessionTitle: sessionTitle,
            disciplineCategory: disciplineCategory,
            plannedDurationMinutes: plannedDurationMinutes,
            scheduledDay: scheduledDay,
            sessionNotes: sessionNotes,
            isMarkedFavorite: isMarkedFavorite,
            completedAt: preservedCompletedAt,
            elapsedSeconds: preservedElapsedSeconds
        )
        journalStore.saveWorkoutSession(entry)
        dismiss()
    }

    private static func signature(
        title: String,
        category: WorkoutDisciplineCategory,
        minutes: Int,
        day: Date,
        notes: String,
        favorite: Bool
    ) -> String {
        "\(title)|\(category.rawValue)|\(minutes)|\(day.timeIntervalSince1970)|\(notes)|\(favorite)"
    }
}
