import Foundation

struct DisciplineJournalPersistenceStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadSnapshot() -> DisciplineJournalSnapshot {
        guard let data = defaults.data(forKey: DisciplinePreferenceKeyNames.journalSnapshotJSON) else {
            return .emptyJournal
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode(DisciplineJournalSnapshot.self, from: data)) ?? .emptyJournal
    }

    func saveSnapshot(_ snapshot: DisciplineJournalSnapshot) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(snapshot) else { return }
        defaults.set(data, forKey: DisciplinePreferenceKeyNames.journalSnapshotJSON)
    }
}
