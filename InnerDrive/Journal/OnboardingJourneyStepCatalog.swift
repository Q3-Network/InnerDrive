import Foundation

enum OnboardingJourneyStepCatalog {
    static let orderedSteps: [OnboardingJourneyStepDefinition] = [
        OnboardingJourneyStepDefinition(
            identifier: 0,
            illustrationAssetName: "Motivation",
            titleText: "A quieter kind of drive",
            bodyText: "Inner Drive keeps training, sleep, and focus in one calm place. Small promises, kept daily."
        ),
        OnboardingJourneyStepDefinition(
            identifier: 1,
            illustrationAssetName: "PhysicalActivity",
            titleText: "Plan the work",
            bodyText: "Choose a session, set the minutes, and mark it done. Strength, cardio, mobility, and recovery live together."
        ),
        OnboardingJourneyStepDefinition(
            identifier: 2,
            illustrationAssetName: "Sleep",
            titleText: "Protect your sleep",
            bodyText: "Log bedtime and waking, then see how the week feels. Rest is part of the plan."
        ),
        OnboardingJourneyStepDefinition(
            identifier: 3,
            illustrationAssetName: "Focus",
            titleText: "Hold your attention",
            bodyText: "Set an intention, start a timer, and keep the block. The journal stays on this device."
        )
    ]
}
