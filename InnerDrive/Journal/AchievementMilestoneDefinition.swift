import Foundation

struct AchievementMilestoneDefinition: Identifiable, Equatable {
    let assetName: String
    let titleText: String
    let detailText: String
    let isUnlocked: Bool
    var id: String { assetName }
}
