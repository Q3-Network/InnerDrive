import Foundation

struct CompletedFocusIntervalEntry: Identifiable, Codable, Equatable {
    var identifier: UUID
    var intentionPhrase: String
    var plannedMinutes: Int
    var elapsedSeconds: Int
    var startedAt: Date
    var isMarkedFavorite: Bool
    var id: UUID { identifier }
}
