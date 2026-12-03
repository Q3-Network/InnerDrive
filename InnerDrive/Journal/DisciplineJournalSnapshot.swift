import Foundation

struct DisciplineJournalSnapshot: Codable, Equatable {
    var plannedWorkoutSessions: [PlannedWorkoutSessionEntry]
    var loggedSleepNights: [LoggedSleepNightEntry]
    var completedFocusIntervals: [CompletedFocusIntervalEntry]
    var dailyChecklists: [DailyDisciplineChecklistEntry]
    var preferredDisplayName: String
    var hasFinishedOnboardingJourney: Bool
    var remindersEnabled: Bool
    var reminderHour: Int
    var reminderMinute: Int
    var activeWorkoutIdentifier: UUID?
    var workoutAccumulatedSeconds: Int
    var workoutRunningSince: Date?
    var focusIntentionPhrase: String
    var focusPlannedMinutes: Int
    var focusAccumulatedSeconds: Int
    var focusRunningSince: Date?
    var focusSessionStartedAt: Date?

    static let emptyJournal = DisciplineJournalSnapshot(
        plannedWorkoutSessions: [],
        loggedSleepNights: [],
        completedFocusIntervals: [],
        dailyChecklists: [],
        preferredDisplayName: "",
        hasFinishedOnboardingJourney: false,
        remindersEnabled: false,
        reminderHour: 8,
        reminderMinute: 0,
        activeWorkoutIdentifier: nil,
        workoutAccumulatedSeconds: 0,
        workoutRunningSince: nil,
        focusIntentionPhrase: "",
        focusPlannedMinutes: 25,
        focusAccumulatedSeconds: 0,
        focusRunningSince: nil,
        focusSessionStartedAt: nil
    )
}
