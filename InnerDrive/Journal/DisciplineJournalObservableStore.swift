import Combine
import Foundation
import SwiftUI

final class DisciplineJournalObservableStore: ObservableObject {
    @Published private(set) var snapshot: DisciplineJournalSnapshot
    @Published var displayClock: Date = Date()
    @Published var reminderAuthorizationWasDenied: Bool = false

    private let persistenceStore: DisciplineJournalPersistenceStore

    init(persistenceStore: DisciplineJournalPersistenceStore = DisciplineJournalPersistenceStore()) {
        self.persistenceStore = persistenceStore
        let loaded = persistenceStore.loadSnapshot()
        if Self.isRetiredSeededPreview(loaded) {
            snapshot = .emptyJournal
            persistenceStore.saveSnapshot(.emptyJournal)
        } else {
            snapshot = loaded
        }
        if snapshot.remindersEnabled {
            DailyReminderNotificationScheduler.scheduleWithoutPrompt(hour: snapshot.reminderHour, minute: snapshot.reminderMinute)
        }
    }

    private static func isRetiredSeededPreview(_ snapshot: DisciplineJournalSnapshot) -> Bool {
        snapshot.preferredDisplayName == "Alex"
            && snapshot.focusIntentionPhrase == "One clean block"
            && snapshot.plannedWorkoutSessions.contains { $0.sessionTitle == "Morning strength" }
            && snapshot.plannedWorkoutSessions.contains { $0.sessionTitle == "Ring practice" }
            && snapshot.completedFocusIntervals.contains { $0.intentionPhrase == "Write the plan" }
    }

    func persistJournalSnapshot() {
        persistenceStore.saveSnapshot(snapshot)
    }

    func refreshDisplayClock(now: Date) {
        displayClock = now
        guard snapshot.focusRunningSince != nil else { return }
        if focusElapsedSeconds(at: now) >= snapshot.focusPlannedMinutes * 60 {
            finishFocusInterval(shouldSave: true)
        }
    }

    func greetingLine(now: Date = Date()) -> String {
        let hour = Calendar.current.component(.hour, from: now)
        let salutation: String
        switch hour {
        case 5 ..< 12:
            salutation = "Good morning"
        case 12 ..< 17:
            salutation = "Good afternoon"
        default:
            salutation = "Good evening"
        }
        let name = snapshot.preferredDisplayName.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty { return salutation }
        return "\(salutation), \(name)"
    }

    func todayChecklist(now: Date = Date()) -> DailyDisciplineChecklistEntry {
        let day = DisciplineJournalCalendarArithmetic.startOfDay(now)
        if let existing = snapshot.dailyChecklists.first(where: { DisciplineJournalCalendarArithmetic.isSameDay($0.checklistDay, day) }) {
            return existing
        }
        return DailyDisciplineChecklistEntry(
            identifier: UUID(),
            checklistDay: day,
            movementCompleted: false,
            restCompleted: false,
            concentrationCompleted: false,
            intentionText: ""
        )
    }

    func ensureTodayChecklistExists(now: Date = Date()) {
        let day = DisciplineJournalCalendarArithmetic.startOfDay(now)
        guard !snapshot.dailyChecklists.contains(where: { DisciplineJournalCalendarArithmetic.isSameDay($0.checklistDay, day) }) else { return }
        mutateSnapshot { copy in
            copy.dailyChecklists.append(
                DailyDisciplineChecklistEntry(
                    identifier: UUID(),
                    checklistDay: day,
                    movementCompleted: false,
                    restCompleted: false,
                    concentrationCompleted: false,
                    intentionText: ""
                )
            )
        }
    }

    func updateTodayIntention(_ text: String, now: Date = Date()) {
        ensureTodayChecklistExists(now: now)
        let day = DisciplineJournalCalendarArithmetic.startOfDay(now)
        let limited = String(text.prefix(80))
        mutateSnapshot { copy in
            guard let index = copy.dailyChecklists.firstIndex(where: { DisciplineJournalCalendarArithmetic.isSameDay($0.checklistDay, day) }) else { return }
            copy.dailyChecklists[index].intentionText = limited
        }
    }

    func toggleTodayMovement(now: Date = Date()) {
        toggleChecklistFlag(now: now) { $0.movementCompleted.toggle() }
    }

    func toggleTodayRest(now: Date = Date()) {
        toggleChecklistFlag(now: now) { $0.restCompleted.toggle() }
    }

    func toggleTodayConcentration(now: Date = Date()) {
        toggleChecklistFlag(now: now) { $0.concentrationCompleted.toggle() }
    }

    func updatePreferredDisplayName(_ name: String) {
        let limited = String(name.prefix(32))
        mutateSnapshot { copy in
            copy.preferredDisplayName = limited
        }
    }

    func markOnboardingJourneyFinished() {
        mutateSnapshot { copy in
            copy.hasFinishedOnboardingJourney = true
        }
    }

    func updateReminderSchedule(isEnabled: Bool, hour: Int, minute: Int) {
        let safeHour = min(23, max(0, hour))
        let safeMinute = min(59, max(0, minute))
        mutateSnapshot { copy in
            copy.reminderHour = safeHour
            copy.reminderMinute = safeMinute
        }
        if !isEnabled {
            mutateSnapshot { copy in
                copy.remindersEnabled = false
            }
            DailyReminderNotificationScheduler.cancelPendingReminder()
            return
        }
        DailyReminderNotificationScheduler.requestPermissionAndSchedule(hour: safeHour, minute: safeMinute) { granted in
            self.mutateSnapshot { copy in
                copy.remindersEnabled = granted
            }
            self.reminderAuthorizationWasDenied = !granted
            if granted {
                DailyReminderNotificationScheduler.scheduleWithoutPrompt(hour: safeHour, minute: safeMinute)
            }
        }
    }

    func highlightedWorkout(now: Date = Date()) -> PlannedWorkoutSessionEntry? {
        let start = DisciplineJournalCalendarArithmetic.startOfDay(now)
        let pending = snapshot.plannedWorkoutSessions.filter { $0.completedAt == nil }
        let today = pending
            .filter { DisciplineJournalCalendarArithmetic.isSameDay($0.scheduledDay, start) }
            .sorted { $0.sessionTitle < $1.sessionTitle }
        if let firstToday = today.first { return firstToday }
        return pending
            .filter { $0.scheduledDay >= start }
            .sorted { $0.scheduledDay < $1.scheduledDay }
            .first
    }

    func latestSleepNight() -> LoggedSleepNightEntry? {
        snapshot.loggedSleepNights.max { $0.wokeUpAt < $1.wokeUpAt }
    }

    func latestFocusInterval() -> CompletedFocusIntervalEntry? {
        snapshot.completedFocusIntervals.max { $0.startedAt < $1.startedAt }
    }

    func workoutSession(identifier: UUID) -> PlannedWorkoutSessionEntry? {
        snapshot.plannedWorkoutSessions.first { $0.identifier == identifier }
    }

    func sleepNight(identifier: UUID) -> LoggedSleepNightEntry? {
        snapshot.loggedSleepNights.first { $0.identifier == identifier }
    }

    func workouts(matching filter: TrainingSessionFilterChoice) -> [PlannedWorkoutSessionEntry] {
        let sorted = snapshot.plannedWorkoutSessions.sorted { lhs, rhs in
            if lhs.scheduledDay != rhs.scheduledDay { return lhs.scheduledDay > rhs.scheduledDay }
            return lhs.sessionTitle < rhs.sessionTitle
        }
        switch filter {
        case .everySession:
            return sorted
        case .favoriteSessions:
            return sorted.filter(\.isMarkedFavorite)
        default:
            guard let category = filter.matchingCategory else { return sorted }
            return sorted.filter { $0.disciplineCategory == category }
        }
    }

    func completedWorkoutHistory() -> [PlannedWorkoutSessionEntry] {
        snapshot.plannedWorkoutSessions
            .filter { $0.completedAt != nil }
            .sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
    }

    func sleepNightHistory() -> [LoggedSleepNightEntry] {
        snapshot.loggedSleepNights.sorted { $0.wokeUpAt > $1.wokeUpAt }
    }

    func focusIntervalHistory() -> [CompletedFocusIntervalEntry] {
        snapshot.completedFocusIntervals.sorted { $0.startedAt > $1.startedAt }
    }

    func saveWorkoutSession(_ entry: PlannedWorkoutSessionEntry) {
        let cleanedTitle = entry.sessionTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTitle.isEmpty else { return }
        guard (5 ... 180).contains(entry.plannedDurationMinutes) else { return }
        var stored = entry
        stored.sessionTitle = String(cleanedTitle.prefix(60))
        stored.sessionNotes = String(entry.sessionNotes.prefix(280))
        stored.scheduledDay = DisciplineJournalCalendarArithmetic.startOfDay(entry.scheduledDay)
        let today = DisciplineJournalCalendarArithmetic.startOfDay(Date())
        if stored.completedAt == nil, stored.scheduledDay < today {
            stored.scheduledDay = today
        }
        mutateSnapshot { copy in
            if let index = copy.plannedWorkoutSessions.firstIndex(where: { $0.identifier == stored.identifier }) {
                copy.plannedWorkoutSessions[index] = stored
            } else {
                copy.plannedWorkoutSessions.append(stored)
            }
        }
    }

    func deleteWorkoutSession(identifier: UUID) {
        mutateSnapshot { copy in
            copy.plannedWorkoutSessions.removeAll { $0.identifier == identifier }
            if copy.activeWorkoutIdentifier == identifier {
                copy.activeWorkoutIdentifier = nil
                copy.workoutAccumulatedSeconds = 0
                copy.workoutRunningSince = nil
            }
        }
    }

    func toggleWorkoutFavorite(identifier: UUID) {
        mutateSnapshot { copy in
            guard let index = copy.plannedWorkoutSessions.firstIndex(where: { $0.identifier == identifier }) else { return }
            copy.plannedWorkoutSessions[index].isMarkedFavorite.toggle()
        }
    }

    func markWorkoutSessionCompleted(identifier: UUID, now: Date = Date()) {
        mutateSnapshot { copy in
            guard let index = copy.plannedWorkoutSessions.firstIndex(where: { $0.identifier == identifier }) else { return }
            guard copy.plannedWorkoutSessions[index].completedAt == nil else { return }
            let timed = copy.activeWorkoutIdentifier == identifier
                ? DisciplineJournalCalendarArithmetic.combinedElapsedSeconds(
                    accumulated: copy.workoutAccumulatedSeconds,
                    runningSince: copy.workoutRunningSince,
                    now: now
                )
                : copy.plannedWorkoutSessions[index].elapsedSeconds
            let planned = copy.plannedWorkoutSessions[index].plannedDurationMinutes * 60
            copy.plannedWorkoutSessions[index].elapsedSeconds = timed > 0 ? timed : planned
            copy.plannedWorkoutSessions[index].completedAt = now
            if copy.activeWorkoutIdentifier == identifier {
                copy.activeWorkoutIdentifier = nil
                copy.workoutAccumulatedSeconds = 0
                copy.workoutRunningSince = nil
            }
            Self.markChecklist(&copy, movement: true, rest: nil, concentration: nil, now: now)
        }
    }

    func beginWorkoutTimer(identifier: UUID, now: Date = Date()) {
        guard let session = workoutSession(identifier: identifier), session.completedAt == nil else { return }
        mutateSnapshot { copy in
            if copy.activeWorkoutIdentifier != identifier {
                if let previous = copy.activeWorkoutIdentifier,
                   let previousIndex = copy.plannedWorkoutSessions.firstIndex(where: { $0.identifier == previous }) {
                    let elapsed = DisciplineJournalCalendarArithmetic.combinedElapsedSeconds(
                        accumulated: copy.workoutAccumulatedSeconds,
                        runningSince: copy.workoutRunningSince,
                        now: now
                    )
                    copy.plannedWorkoutSessions[previousIndex].elapsedSeconds = elapsed
                }
                let existingElapsed = copy.plannedWorkoutSessions.first(where: { $0.identifier == identifier })?.elapsedSeconds ?? 0
                copy.activeWorkoutIdentifier = identifier
                copy.workoutAccumulatedSeconds = existingElapsed
                copy.workoutRunningSince = nil
            }
            if copy.workoutRunningSince == nil {
                copy.workoutRunningSince = now
            }
        }
    }

    func pauseWorkoutTimer(now: Date = Date()) {
        guard snapshot.workoutRunningSince != nil, let identifier = snapshot.activeWorkoutIdentifier else { return }
        let elapsed = workoutElapsedSeconds(at: now)
        mutateSnapshot { copy in
            copy.workoutAccumulatedSeconds = elapsed
            copy.workoutRunningSince = nil
            if let index = copy.plannedWorkoutSessions.firstIndex(where: { $0.identifier == identifier }) {
                copy.plannedWorkoutSessions[index].elapsedSeconds = elapsed
            }
        }
    }

    func stopWorkoutTimer(now: Date = Date()) {
        guard let identifier = snapshot.activeWorkoutIdentifier else { return }
        let elapsed = workoutElapsedSeconds(at: now)
        mutateSnapshot { copy in
            copy.activeWorkoutIdentifier = nil
            copy.workoutAccumulatedSeconds = 0
            copy.workoutRunningSince = nil
            guard let index = copy.plannedWorkoutSessions.firstIndex(where: { $0.identifier == identifier }) else { return }
            copy.plannedWorkoutSessions[index].elapsedSeconds = elapsed
            if elapsed > 0 {
                copy.plannedWorkoutSessions[index].completedAt = now
                Self.markChecklist(&copy, movement: true, rest: nil, concentration: nil, now: now)
            }
        }
    }

    func workoutElapsedSeconds(at now: Date) -> Int {
        DisciplineJournalCalendarArithmetic.combinedElapsedSeconds(
            accumulated: snapshot.workoutAccumulatedSeconds,
            runningSince: snapshot.workoutRunningSince,
            now: now
        )
    }

    func saveSleepNight(_ entry: LoggedSleepNightEntry, now: Date = Date()) {
        let hours = entry.wokeUpAt.timeIntervalSince(entry.fellAsleepAt) / 3600
        guard entry.wokeUpAt > entry.fellAsleepAt else { return }
        guard hours >= 0.25, hours <= 16 else { return }
        guard entry.wokeUpAt <= now.addingTimeInterval(90) else { return }
        guard (1 ... 5).contains(entry.restfulnessScore) else { return }
        var stored = entry
        stored.nightNotes = String(entry.nightNotes.prefix(280))
        mutateSnapshot { copy in
            if let index = copy.loggedSleepNights.firstIndex(where: { $0.identifier == stored.identifier }) {
                copy.loggedSleepNights[index] = stored
            } else {
                copy.loggedSleepNights.append(stored)
            }
            Self.markChecklist(&copy, movement: nil, rest: true, concentration: nil, now: stored.wokeUpAt)
        }
    }

    func deleteSleepNight(identifier: UUID) {
        mutateSnapshot { copy in
            copy.loggedSleepNights.removeAll { $0.identifier == identifier }
        }
    }

    func updateFocusIntentionPhrase(_ text: String) {
        let limited = String(text.prefix(80))
        mutateSnapshot { copy in
            copy.focusIntentionPhrase = limited
        }
    }

    func updateFocusPlannedMinutes(_ minutes: Int) {
        guard snapshot.focusRunningSince == nil else { return }
        guard [15, 25, 45, 60].contains(minutes) else { return }
        mutateSnapshot { copy in
            copy.focusPlannedMinutes = minutes
        }
    }

    func beginFocusInterval(now: Date = Date()) -> Bool {
        let phrase = snapshot.focusIntentionPhrase.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !phrase.isEmpty else { return false }
        guard snapshot.focusPlannedMinutes >= 5 else { return false }
        if snapshot.focusRunningSince != nil { return true }
        mutateSnapshot { copy in
            if copy.focusSessionStartedAt == nil || copy.focusAccumulatedSeconds == 0 {
                copy.focusSessionStartedAt = now
            }
            copy.focusRunningSince = now
        }
        return true
    }

    func pauseFocusInterval(now: Date = Date()) {
        guard snapshot.focusRunningSince != nil else { return }
        let elapsed = focusElapsedSeconds(at: now)
        mutateSnapshot { copy in
            copy.focusAccumulatedSeconds = elapsed
            copy.focusRunningSince = nil
        }
    }

    func finishFocusInterval(shouldSave: Bool, now: Date = Date()) {
        let elapsed = focusElapsedSeconds(at: now)
        let phrase = snapshot.focusIntentionPhrase.trimmingCharacters(in: .whitespacesAndNewlines)
        let planned = snapshot.focusPlannedMinutes
        let started = snapshot.focusSessionStartedAt ?? now
        let hasActiveBlock = snapshot.focusRunningSince != nil || snapshot.focusAccumulatedSeconds > 0 || snapshot.focusSessionStartedAt != nil
        guard hasActiveBlock else { return }
        mutateSnapshot { copy in
            copy.focusRunningSince = nil
            copy.focusAccumulatedSeconds = 0
            copy.focusSessionStartedAt = nil
            guard shouldSave, elapsed >= 5, !phrase.isEmpty else { return }
            copy.completedFocusIntervals.append(
                CompletedFocusIntervalEntry(
                    identifier: UUID(),
                    intentionPhrase: phrase,
                    plannedMinutes: planned,
                    elapsedSeconds: min(elapsed, planned * 60),
                    startedAt: started,
                    isMarkedFavorite: false
                )
            )
            Self.markChecklist(&copy, movement: nil, rest: nil, concentration: true, now: now)
        }
    }

    func focusElapsedSeconds(at now: Date) -> Int {
        DisciplineJournalCalendarArithmetic.combinedElapsedSeconds(
            accumulated: snapshot.focusAccumulatedSeconds,
            runningSince: snapshot.focusRunningSince,
            now: now
        )
    }

    func focusRemainingSeconds(at now: Date) -> Int {
        max(0, snapshot.focusPlannedMinutes * 60 - focusElapsedSeconds(at: now))
    }

    func toggleFocusFavorite(identifier: UUID) {
        mutateSnapshot { copy in
            guard let index = copy.completedFocusIntervals.firstIndex(where: { $0.identifier == identifier }) else { return }
            copy.completedFocusIntervals[index].isMarkedFavorite.toggle()
        }
    }

    func deleteFocusInterval(identifier: UUID) {
        mutateSnapshot { copy in
            copy.completedFocusIntervals.removeAll { $0.identifier == identifier }
        }
    }

    func weeklyBalance(now: Date = Date()) -> WeeklyDisciplineBalanceSummary {
        let interval = DisciplineJournalCalendarArithmetic.weekInterval(containing: now)
        let trainingMinutes = snapshot.plannedWorkoutSessions.reduce(0) { partial, session in
            guard let completedAt = session.completedAt, Self.contains(interval, completedAt) else { return partial }
            return partial + max(session.elapsedSeconds, 0) / 60
        }
        let sleepHours = snapshot.loggedSleepNights.reduce(0.0) { partial, night in
            guard Self.contains(interval, night.wokeUpAt) else { return partial }
            return partial + night.durationHours
        }
        let focusMinutes = snapshot.completedFocusIntervals.reduce(0) { partial, intervalEntry in
            guard Self.contains(interval, intervalEntry.startedAt) else { return partial }
            return partial + max(intervalEntry.elapsedSeconds, 0) / 60
        }
        return WeeklyDisciplineBalanceSummary(
            trainingMinutes: trainingMinutes,
            sleepHours: sleepHours,
            focusMinutes: focusMinutes
        )
    }

    func recentSleepBars(now: Date = Date(), dayCount: Int = 7) -> [DailySleepDurationBar] {
        let calendar = Calendar.current
        let today = DisciplineJournalCalendarArithmetic.startOfDay(now, calendar: calendar)
        return (0 ..< dayCount).reversed().map { offset in
            let day = calendar.date(byAdding: .day, value: -offset, to: today) ?? today
            let hours = snapshot.loggedSleepNights
                .filter { DisciplineJournalCalendarArithmetic.isSameDay($0.wokeUpAt, day, calendar: calendar) }
                .reduce(0.0) { $0 + $1.durationHours }
            return DailySleepDurationBar(day: day, hours: hours)
        }
    }

    func achievementMilestones(now: Date = Date()) -> [AchievementMilestoneDefinition] {
        let workouts = snapshot.plannedWorkoutSessions
        let sleeps = snapshot.loggedSleepNights
        let focuses = snapshot.completedFocusIntervals
        let completed = workouts.filter { $0.completedAt != nil }
        let firstStep = !workouts.isEmpty || !sleeps.isEmpty || !focuses.isEmpty
        let longestFocus = focuses.map(\.elapsedSeconds).max() ?? 0
        let longestWorkout = completed.map(\.elapsedSeconds).max() ?? 0
        let personalBest = max(longestFocus, longestWorkout) >= 20 * 60
        let interval = DisciplineJournalCalendarArithmetic.weekInterval(containing: now)
        var activeDays = Set<Date>()
        for session in completed {
            if let completedAt = session.completedAt, Self.contains(interval, completedAt) {
                activeDays.insert(DisciplineJournalCalendarArithmetic.startOfDay(completedAt))
            }
        }
        for night in sleeps where Self.contains(interval, night.wokeUpAt) {
            activeDays.insert(DisciplineJournalCalendarArithmetic.startOfDay(night.wokeUpAt))
        }
        for block in focuses where Self.contains(interval, block.startedAt) {
            activeDays.insert(DisciplineJournalCalendarArithmetic.startOfDay(block.startedAt))
        }
        let consistency = activeDays.count >= 3
        let goal = !completed.isEmpty
        let balanced = completed.contains { session in
            guard let completedAt = session.completedAt else { return false }
            return Self.contains(interval, completedAt)
        } && sleeps.contains { Self.contains(interval, $0.wokeUpAt) } && focuses.contains { Self.contains(interval, $0.startedAt) }
        let bestMinutes = max(longestFocus, longestWorkout) / 60
        return [
            AchievementMilestoneDefinition(
                assetName: "FirstStep",
                titleText: "First step",
                detailText: firstStep ? "You logged your first promise." : "Save a session, a night, or a focus block.",
                isUnlocked: firstStep
            ),
            AchievementMilestoneDefinition(
                assetName: "PersonalRecord",
                titleText: "Personal best",
                detailText: personalBest ? "Longest block so far is \(bestMinutes) min." : "Hold one block for 20 minutes.",
                isUnlocked: personalBest
            ),
            AchievementMilestoneDefinition(
                assetName: "Consistency",
                titleText: "Consistency",
                detailText: consistency ? "Three active days this week." : "Show up on three days this week.",
                isUnlocked: consistency
            ),
            AchievementMilestoneDefinition(
                assetName: "GoalCompleted",
                titleText: "Goal completed",
                detailText: goal ? "A planned session is marked done." : "Mark a planned session done.",
                isUnlocked: goal
            ),
            AchievementMilestoneDefinition(
                assetName: "BalancedWeek",
                titleText: "Balanced week",
                detailText: balanced ? "Training, sleep, and focus share this week." : "Log all three in the same week.",
                isUnlocked: balanced
            )
        ]
    }

    private func toggleChecklistFlag(now: Date, change: (inout DailyDisciplineChecklistEntry) -> Void) {
        ensureTodayChecklistExists(now: now)
        let day = DisciplineJournalCalendarArithmetic.startOfDay(now)
        mutateSnapshot { copy in
            guard let index = copy.dailyChecklists.firstIndex(where: { DisciplineJournalCalendarArithmetic.isSameDay($0.checklistDay, day) }) else { return }
            change(&copy.dailyChecklists[index])
        }
    }

    private func mutateSnapshot(_ change: (inout DisciplineJournalSnapshot) -> Void) {
        var copy = snapshot
        change(&copy)
        snapshot = copy
        persistenceStore.saveSnapshot(copy)
    }

    private static func contains(_ interval: DateInterval?, _ date: Date) -> Bool {
        guard let interval else { return false }
        return interval.contains(date)
    }

    private static func markChecklist(
        _ copy: inout DisciplineJournalSnapshot,
        movement: Bool?,
        rest: Bool?,
        concentration: Bool?,
        now: Date
    ) {
        let day = DisciplineJournalCalendarArithmetic.startOfDay(now)
        if let index = copy.dailyChecklists.firstIndex(where: { DisciplineJournalCalendarArithmetic.isSameDay($0.checklistDay, day) }) {
            if let movement { copy.dailyChecklists[index].movementCompleted = movement }
            if let rest { copy.dailyChecklists[index].restCompleted = rest }
            if let concentration { copy.dailyChecklists[index].concentrationCompleted = concentration }
        } else {
            copy.dailyChecklists.append(
                DailyDisciplineChecklistEntry(
                    identifier: UUID(),
                    checklistDay: day,
                    movementCompleted: movement ?? false,
                    restCompleted: rest ?? false,
                    concentrationCompleted: concentration ?? false,
                    intentionText: ""
                )
            )
        }
    }
}
