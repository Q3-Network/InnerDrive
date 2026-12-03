import SwiftUI

struct SleepNightEditorSheet: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore
    @Environment(\.dismiss) private var dismiss

    private let existingIdentifier: UUID?
    private let baselineSignature: String

    @State private var fellAsleepAt: Date
    @State private var wokeUpAt: Date
    @State private var restfulnessScore: Int
    @State private var nightNotes: String
    @State private var isCommitting = false
    @State private var showsDiscardConfirmation = false

    init(existingNight: LoggedSleepNightEntry?) {
        existingIdentifier = existingNight?.identifier
        let now = Date()
        let defaultBed = Calendar.current.date(byAdding: .hour, value: -8, to: now) ?? now
        let bed = existingNight?.fellAsleepAt ?? defaultBed
        let wake = existingNight?.wokeUpAt ?? now
        let score = existingNight?.restfulnessScore ?? 3
        let notes = existingNight?.nightNotes ?? ""
        _fellAsleepAt = State(initialValue: bed)
        _wokeUpAt = State(initialValue: wake)
        _restfulnessScore = State(initialValue: score)
        _nightNotes = State(initialValue: notes)
        baselineSignature = Self.signature(bed: bed, wake: wake, score: score, notes: notes)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    dateRow(title: "Bedtime", selection: $fellAsleepAt)
                    dateRow(title: "Wake time", selection: $wokeUpAt)
                    if let validationMessage {
                        Text(validationMessage)
                            .font(TextStyleTypographyScale.captionText())
                            .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    RestfulnessScorePicker(restfulnessScore: $restfulnessScore)
                    TextField("Notes", text: $nightNotes, axis: .vertical)
                        .lineLimit(3 ... 5)
                        .frostEntryChrome()
                        .onChange(of: nightNotes) { value in
                            if value.count > 280 { nightNotes = String(value.prefix(280)) }
                        }
                }
                .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
                .padding(.top, ScreenLayoutSpacingScale.regularGap)
                .padding(.bottom, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(existingIdentifier == nil ? "Log sleep" : "Edit sleep")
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
                PrimaryActionCapsuleButton(titleText: "Save night", isEnabled: validationMessage == nil && !isCommitting, action: saveNight)
                    .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
                    .padding(.vertical, 10)
                    .background(DisciplinePaletteColorTokens.deepNightNavy.opacity(0.94))
            }
            .alert("Discard this night?", isPresented: $showsDiscardConfirmation) {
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

    private func dateRow(title: String, selection: Binding<Date>) -> some View {
        HStack {
            Text(title)
                .font(TextStyleTypographyScale.bodyText())
                .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
            Spacer()
            DatePicker(title, selection: selection, in: ...Date(), displayedComponents: [.date, .hourAndMinute])
                .labelsHidden()
                .tint(DisciplinePaletteColorTokens.softGlowLilac)
        }
    }

    private var validationMessage: String? {
        if wokeUpAt <= fellAsleepAt {
            return "Wake time needs to be after bedtime."
        }
        let hours = wokeUpAt.timeIntervalSince(fellAsleepAt) / 3600
        if hours < 0.25 {
            return "Log at least 15 minutes of rest."
        }
        if hours > 16 {
            return "That stretch is longer than 16 hours."
        }
        if wokeUpAt > Date().addingTimeInterval(90) {
            return "Wake time cannot be in the future."
        }
        return nil
    }

    private var isDirty: Bool {
        Self.signature(bed: fellAsleepAt, wake: wokeUpAt, score: restfulnessScore, notes: nightNotes) != baselineSignature
    }

    private func attemptClose() {
        if isDirty {
            showsDiscardConfirmation = true
        } else {
            dismiss()
        }
    }

    private func saveNight() {
        guard validationMessage == nil, !isCommitting else { return }
        isCommitting = true
        let entry = LoggedSleepNightEntry(
            identifier: existingIdentifier ?? UUID(),
            fellAsleepAt: fellAsleepAt,
            wokeUpAt: wokeUpAt,
            restfulnessScore: restfulnessScore,
            nightNotes: nightNotes
        )
        journalStore.saveSleepNight(entry)
        dismiss()
    }

    private static func signature(bed: Date, wake: Date, score: Int, notes: String) -> String {
        "\(bed.timeIntervalSince1970)|\(wake.timeIntervalSince1970)|\(score)|\(notes)"
    }
}
