import Foundation

enum WorkoutDisciplineCategory: String, Codable, CaseIterable, Identifiable {
    case strengthTraining
    case cardioConditioning
    case mobilityPractice
    case stretchingRoutine
    case bodyweightCircuit
    case recoverySession

    var id: String { rawValue }

    var displayTitle: String {
        switch self {
        case .strengthTraining: return "Strength"
        case .cardioConditioning: return "Cardio"
        case .mobilityPractice: return "Mobility"
        case .stretchingRoutine: return "Stretching"
        case .bodyweightCircuit: return "Bodyweight"
        case .recoverySession: return "Recovery"
        }
    }

    var assetName: String {
        switch self {
        case .strengthTraining: return "Strength"
        case .cardioConditioning: return "Cardio"
        case .mobilityPractice: return "Mobility"
        case .stretchingRoutine: return "Stretching"
        case .bodyweightCircuit: return "Bodyweight"
        case .recoverySession: return "Recovery"
        }
    }
}
