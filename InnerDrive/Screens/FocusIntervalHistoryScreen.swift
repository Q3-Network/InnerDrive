import SwiftUI

struct FocusIntervalHistoryScreen: View {
    @EnvironmentObject private var journalStore: DisciplineJournalObservableStore
    @Environment(\.dismiss) private var dismiss
    @State private var pendingDeleteIdentifier: UUID?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                let history = journalStore.focusIntervalHistory()
                if history.isEmpty {
                    EmptyRegionMessageView(
                        illustrationAssetName: "Concentration",
                        messageText: "Finished focus blocks will gather here."
                    )
                } else {
                    ForEach(history) { block in
                        VolumetricSurfaceCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(block.intentionPhrase)
                                    .font(TextStyleTypographyScale.sectionTitle())
                                    .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text("\(max(block.elapsedSeconds / 60, 1)) min, \(DisciplineJournalCalendarArithmetic.dayLabel(block.startedAt))")
                                    .font(TextStyleTypographyScale.captionText())
                                    .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.75)
                                HStack(spacing: 8) {
                                    CircularAssetActionButton(assetName: "Favorite", accessibilityName: "Favorite") {
                                        journalStore.toggleFocusFavorite(identifier: block.identifier)
                                    }
                                    .opacity(block.isMarkedFavorite ? 1 : 0.45)
                                    Spacer(minLength: 0)
                                    CircularAssetActionButton(assetName: "Delete", accessibilityName: "Delete") {
                                        pendingDeleteIdentifier = block.identifier
                                    }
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
        .navigationTitle("Focus history")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                JournalNavigationBackButton { dismiss() }
            }
        }
        .confirmationDialog(
            "Delete this block?",
            isPresented: Binding(
                get: { pendingDeleteIdentifier != nil },
                set: { if !$0 { pendingDeleteIdentifier = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let identifier = pendingDeleteIdentifier {
                    journalStore.deleteFocusInterval(identifier: identifier)
                }
                pendingDeleteIdentifier = nil
            }
            Button("Cancel", role: .cancel) { pendingDeleteIdentifier = nil }
        }
        .disciplineScreenChrome()
    }
}
