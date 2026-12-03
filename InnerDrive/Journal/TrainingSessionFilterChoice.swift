import Foundation

enum TrainingSessionFilterChoice: String, CaseIterable, Identifiable {
    case everySession
    case strengthTraining
    case cardioConditioning
    case mobilityPractice
    case stretchingRoutine
    case bodyweightCircuit
    case recoverySession
    case favoriteSessions

    var id: String { rawValue }

    var displayTitle: String {
        switch self {
        case .everySession: return "All"
        case .favoriteSessions: return "Favorites"
        case .strengthTraining: return WorkoutDisciplineCategory.strengthTraining.displayTitle
        case .cardioConditioning: return WorkoutDisciplineCategory.cardioConditioning.displayTitle
        case .mobilityPractice: return WorkoutDisciplineCategory.mobilityPractice.displayTitle
        case .stretchingRoutine: return WorkoutDisciplineCategory.stretchingRoutine.displayTitle
        case .bodyweightCircuit: return WorkoutDisciplineCategory.bodyweightCircuit.displayTitle
        case .recoverySession: return WorkoutDisciplineCategory.recoverySession.displayTitle
        }
    }

    var assetName: String? {
        switch self {
        case .everySession: return nil
        case .favoriteSessions: return "Favorite"
        case .strengthTraining: return WorkoutDisciplineCategory.strengthTraining.assetName
        case .cardioConditioning: return WorkoutDisciplineCategory.cardioConditioning.assetName
        case .mobilityPractice: return WorkoutDisciplineCategory.mobilityPractice.assetName
        case .stretchingRoutine: return WorkoutDisciplineCategory.stretchingRoutine.assetName
        case .bodyweightCircuit: return WorkoutDisciplineCategory.bodyweightCircuit.assetName
        case .recoverySession: return WorkoutDisciplineCategory.recoverySession.assetName
        }
    }

    var matchingCategory: WorkoutDisciplineCategory? {
        switch self {
        case .everySession, .favoriteSessions: return nil
        case .strengthTraining: return .strengthTraining
        case .cardioConditioning: return .cardioConditioning
        case .mobilityPractice: return .mobilityPractice
        case .stretchingRoutine: return .stretchingRoutine
        case .bodyweightCircuit: return .bodyweightCircuit
        case .recoverySession: return .recoverySession
        }
    }
}
