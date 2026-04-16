import Foundation
import UserNotifications
import SwiftData

final class NotificationManager {
    static let shared = NotificationManager()

    private init() {}

    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    func scheduleRuralReminder(for date: Date) {
        let calendar = Calendar.current
        guard let reminderDate = calendar.date(byAdding: .day, value: -1, to: date) else { return }

        var components = calendar.dateComponents([.year, .month, .day], from: reminderDate)
        components.hour = 20
        components.minute = 0

        let content = UNMutableNotificationContent()
        content.title = "ForThree"
        content.body = "내일은 농촌 모드! 🌿 자연으로 이동할 준비 하세요"
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: "rural-reminder-\(date.timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func scheduleCityReturnReminder(for date: Date) {
        let calendar = Calendar.current
        guard let reminderDate = calendar.date(byAdding: .day, value: -1, to: date) else { return }

        var components = calendar.dateComponents([.year, .month, .day], from: reminderDate)
        components.hour = 20
        components.minute = 0

        let content = UNMutableNotificationContent()
        content.title = "ForThree"
        content.body = "내일 도시 복귀! 🏙 이번 주도 화이팅이에요"
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: "city-return-\(date.timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func scheduleTaskReminder(for task: TaskItem) {
        guard let dueDate = task.dueDate else { return }

        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: dueDate)
        components.hour = 9
        components.minute = 0

        let content = UNMutableNotificationContent()
        content.title = "미완료 할일 알림"
        content.body = "'\(task.title)' 마감이 오늘이에요!"
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: "task-\(task.id.uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func scheduleWeeklyNotifications(ruralDays: [Int]) {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        for weekOffset in 0..<4 {
            for dayOffset in 0..<7 {
                guard let date = calendar.date(byAdding: .day, value: weekOffset * 7 + dayOffset, to: today) else { continue }
                let weekday = calendar.component(.weekday, from: date) - 1

                if ruralDays.contains(weekday) {
                    let previousDay = calendar.component(.weekday, from: calendar.date(byAdding: .day, value: -1, to: date)!) - 1
                    if !ruralDays.contains(previousDay) {
                        scheduleRuralReminder(for: date)
                    }
                } else {
                    let previousDay = calendar.component(.weekday, from: calendar.date(byAdding: .day, value: -1, to: date)!) - 1
                    if ruralDays.contains(previousDay) {
                        scheduleCityReturnReminder(for: date)
                    }
                }
            }
        }
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
