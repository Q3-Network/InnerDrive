import Foundation

enum DisciplineJourneyTabDestination: String, CaseIterable, Identifiable {
    case todayOverview
    case trainingPlanner
    case sleepJournal
    case focusTimer
    case progressMilestones

    var id: String { rawValue }

    var titleText: String {
        switch self {
        case .todayOverview: return "Today"
        case .trainingPlanner: return "Training"
        case .sleepJournal: return "Sleep"
        case .focusTimer: return "Focus"
        case .progressMilestones: return "Progress"
        }
    }

    var assetName: String {
        switch self {
        case .todayOverview: return "Today"
        case .trainingPlanner: return "Training-1"
        case .sleepJournal: return "Sleep-1"
        case .focusTimer: return "Focus-1"
        case .progressMilestones: return "Progress"
        }
    }
}
