import Foundation

struct PlannedWorkoutSessionEntry: Identifiable, Codable, Equatable {
    var identifier: UUID
    var sessionTitle: String
    var disciplineCategory: WorkoutDisciplineCategory
    var plannedDurationMinutes: Int
    var scheduledDay: Date
    var sessionNotes: String
    var isMarkedFavorite: Bool
    var completedAt: Date?
    var elapsedSeconds: Int
    var id: UUID { identifier }
}
