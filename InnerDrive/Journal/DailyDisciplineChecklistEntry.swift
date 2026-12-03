import Foundation

struct DailyDisciplineChecklistEntry: Identifiable, Codable, Equatable {
    var identifier: UUID
    var checklistDay: Date
    var movementCompleted: Bool
    var restCompleted: Bool
    var concentrationCompleted: Bool
    var intentionText: String
    var id: UUID { identifier }
}
