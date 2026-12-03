import SwiftUI

struct PersonalPreferenceSettingsScreen: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore
    @Environment(\.dismiss) private var dismiss
    @State private var isPrivacyPolicyPresented = false
    @FocusState private var isNameFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Your name")
                        .font(TextStyleTypographyScale.captionText())
                        .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
                    ZStack(alignment: .leading) {
                        if journalStore.snapshot.preferredDisplayName.isEmpty {
                            Text("How should we greet you?")
                                .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                        }
                        TextField("", text: Binding(
                            get: { journalStore.snapshot.preferredDisplayName },
                            set: { journalStore.updatePreferredDisplayName($0) }
                        ))
                        .focused($isNameFocused)
                        .submitLabel(.done)
                    }
                    .frostEntryChrome()
                    Toggle(isOn: reminderBinding) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Daily reminder")
                                .font(TextStyleTypographyScale.bodyText())
                                .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                            Text("A quiet nudge at the time you choose.")
                                .font(TextStyleTypographyScale.captionText())
                                .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .tint(DisciplinePaletteColorTokens.violetActionBlue)
                    if journalStore.snapshot.remindersEnabled {
                        DatePicker(
                            "Reminder time",
                            selection: reminderTimeBinding,
                            displayedComponents: .hourAndMinute
                        )
                        .datePickerStyle(.compact)
                        .tint(DisciplinePaletteColorTokens.softGlowLilac)
                        .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                    }
                    Button {
                        isPrivacyPolicyPresented = true
                    } label: {
                        HStack {
                            Text("Privacy Policy")
                                .font(TextStyleTypographyScale.bodyText())
                                .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                            Spacer()
                            FramedAssetIllustrationView(assetName: "Back", sideLength: 16)
                                .rotationEffect(.degrees(180))
                        }
                        .padding(14)
                        .background(OrbitLensPlate())
                    }
                    .buttonStyle(PressedSurfaceButtonStyle())
                    Text("Your journal stays on this device.")
                        .font(TextStyleTypographyScale.captionText())
                        .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
                .padding(.top, ScreenLayoutSpacingScale.regularGap)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        HeaderAssetActionPlate(assetName: "Close", sideLength: 20)
                    }
                    .accessibilityLabel("Close")
                }
            }
            .sheet(isPresented: $isPrivacyPolicyPresented) {
                PrivacyPolicyReadingSheet(onClose: { isPrivacyPolicyPresented = false })
            }
            .alert("Notifications are off", isPresented: $journalStore.reminderAuthorizationWasDenied) {
                Button("OK", role: .cancel) {
                    journalStore.reminderAuthorizationWasDenied = false
                }
            } message: {
                Text("Turn on notifications for Inner Drive in Settings if you want a daily nudge.")
            }
            .disciplineScreenChrome()
        }
        .presentationDragIndicator(.visible)
    }

    private var reminderBinding: Binding<Bool> {
        Binding(
            get: { journalStore.snapshot.remindersEnabled },
            set: { enabled in
                journalStore.updateReminderSchedule(
                    isEnabled: enabled,
                    hour: journalStore.snapshot.reminderHour,
                    minute: journalStore.snapshot.reminderMinute
                )
            }
        )
    }

    private var reminderTimeBinding: Binding<Date> {
        Binding(
            get: {
                var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
                components.hour = journalStore.snapshot.reminderHour
                components.minute = journalStore.snapshot.reminderMinute
                return Calendar.current.date(from: components) ?? Date()
            },
            set: { newValue in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                journalStore.updateReminderSchedule(
                    isEnabled: true,
                    hour: parts.hour ?? 8,
                    minute: parts.minute ?? 0
                )
            }
        )
    }
}
