import Foundation

struct LoggedSleepNightEntry: Identifiable, Codable, Equatable {
    var identifier: UUID
    var fellAsleepAt: Date
    var wokeUpAt: Date
    var restfulnessScore: Int
    var nightNotes: String
    var id: UUID { identifier }

    var durationHours: Double {
        max(0, wokeUpAt.timeIntervalSince(fellAsleepAt) / 3600)
    }
}
