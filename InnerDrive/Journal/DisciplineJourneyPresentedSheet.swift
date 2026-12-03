import Foundation

enum DisciplineJourneyPresentedSheet: Identifiable, Equatable {
    case personalPreferences
    case workoutEditor(UUID?)
    case sleepEditor(UUID?)

    var id: String {
        switch self {
        case .personalPreferences:
            return "personalPreferences"
        case .workoutEditor(let identifier):
            return "workoutEditor-\(identifier?.uuidString ?? "new")"
        case .sleepEditor(let identifier):
            return "sleepEditor-\(identifier?.uuidString ?? "new")"
        }
    }
}
