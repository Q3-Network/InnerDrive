import SwiftUI

struct WorkoutSessionSummaryRow: View {
    let session: PlannedWorkoutSessionEntry
    let isActive: Bool
    let isRunning: Bool
    let elapsedSeconds: Int
    let onToggleFavorite: () -> Void
    let onEdit: () -> Void
    let onPlay: () -> Void
    let onPause: () -> Void
    let onStop: () -> Void
    let onComplete: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VolumetricSurfaceCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    FramedAssetIllustrationView(assetName: session.disciplineCategory.assetName, sideLength: 48)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(session.sessionTitle)
                            .font(TextStyleTypographyScale.sectionTitle())
                            .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(spacing: 6) {
                            FramedAssetIllustrationView(assetName: "Calendar", sideLength: 14)
                            Text(DisciplineJournalCalendarArithmetic.dayLabel(session.scheduledDay))
                                .font(TextStyleTypographyScale.captionText())
                                .foregroundColor(DisciplinePaletteColorTokens.mutedFrostText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        Text("\(session.disciplineCategory.displayTitle), \(session.plannedDurationMinutes) min")
                            .font(TextStyleTypographyScale.captionText())
                            .foregroundColor(DisciplinePaletteColorTokens.softGlowLilac)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        if session.completedAt != nil {
                            Text("Done")
                                .font(TextStyleTypographyScale.captionText())
                                .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                        } else if isActive {
                            Text(DisciplineJournalCalendarArithmetic.clockLabel(seconds: elapsedSeconds))
                                .font(TextStyleTypographyScale.sectionTitle())
                                .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 0)
                }
                HStack(spacing: 8) {
                    CircularAssetActionButton(assetName: "Favorite", accessibilityName: "Favorite", action: onToggleFavorite)
                        .opacity(session.isMarkedFavorite ? 1 : 0.45)
                    CircularAssetActionButton(assetName: "Edit", accessibilityName: "Edit", action: onEdit)
                    if session.completedAt == nil {
                        if isRunning {
                            CircularAssetActionButton(assetName: "Pause", accessibilityName: "Pause", action: onPause)
                        } else {
                            CircularAssetActionButton(assetName: "Play", accessibilityName: "Play", action: onPlay)
                        }
                        if isActive {
                            CircularAssetActionButton(assetName: "Stop", accessibilityName: "Stop", action: onStop)
                        }
                    }
                    Spacer(minLength: 0)
                    CircularAssetActionButton(assetName: "Delete", accessibilityName: "Delete", action: onDelete)
                }
                if session.completedAt == nil {
                    QuietTextActionButton(titleText: "Mark done", action: onComplete)
                }
            }
        }
    }
}
