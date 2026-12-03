import Foundation

struct OnboardingJourneyStepDefinition: Identifiable, Equatable {
    let identifier: Int
    let illustrationAssetName: String
    let titleText: String
    let bodyText: String
    var id: Int { identifier }
}
