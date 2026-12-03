import Foundation

struct DailySleepDurationBar: Identifiable, Equatable {
    let day: Date
    let hours: Double
    var id: Date { day }
}
