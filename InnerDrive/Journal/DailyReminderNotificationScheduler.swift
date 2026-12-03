import Foundation
import UserNotifications

enum DailyReminderNotificationScheduler {
    static let requestIdentifier = "dailyDisciplineReminderNotification"

    static func scheduleWithoutPrompt(hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Inner Drive"
        content.body = "A small block of training, rest, or focus is waiting."
        content.sound = .default
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: requestIdentifier, content: content, trigger: trigger)
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [requestIdentifier])
        center.add(request)
    }

    static func requestPermissionAndSchedule(hour: Int, minute: Int, completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            if granted {
                scheduleWithoutPrompt(hour: hour, minute: minute)
            }
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }

    static func cancelPendingReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [requestIdentifier])
    }
}
