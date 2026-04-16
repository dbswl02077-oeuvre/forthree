import Foundation
import SwiftData
import SwiftUI

@Observable
final class HomeViewModel {
    private var modelContext: ModelContext

    var userName: String = ""
    var todayMode: DayMode = .city
    var todayLocationName: String?
    var weekDays: [(date: Date, mode: DayMode, isToday: Bool)] = []
    var todayTasks: [TaskItem] = []
    var recommendedPlaces: [RuralPlace] = []

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadData()
    }

    func loadData() {
        loadProfile()
        loadTodayMode()
        loadWeekDays()
        loadTodayTasks()
        loadRecommendedPlaces()
    }

    private func loadProfile() {
        let descriptor = FetchDescriptor<UserProfile>()
        if let profile = try? modelContext.fetch(descriptor).first {
            userName = profile.name
            determineTodayMode(profile: profile)
        }
    }

    private func determineTodayMode(profile: UserProfile) {
        let calendar = Calendar.current
        let todayWeekday = calendar.component(.weekday, from: Date()) - 1 // 0=Sun
        todayMode = profile.defaultRuralDays.contains(todayWeekday) ? .rural : .city
    }

    private func loadTodayMode() {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        let endOfToday = calendar.date(byAdding: .day, value: 1, to: startOfToday)!

        var descriptor = FetchDescriptor<DayEntry>(
            predicate: #Predicate { entry in
                entry.date >= startOfToday && entry.date < endOfToday
            }
        )
        descriptor.fetchLimit = 1

        if let entry = try? modelContext.fetch(descriptor).first {
            todayMode = entry.mode
            todayLocationName = entry.locationName
        }
    }

    private func loadWeekDays() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) else { return }

        let profile = (try? modelContext.fetch(FetchDescriptor<UserProfile>()))?.first
        let ruralDays = profile?.defaultRuralDays ?? [5, 6, 0]

        weekDays = (0..<7).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: weekStart) else { return nil }
            let weekday = calendar.component(.weekday, from: date) - 1
            let mode: DayMode = ruralDays.contains(weekday) ? .rural : .city
            let isToday = calendar.isDate(date, inSameDayAs: today)
            return (date: date, mode: mode, isToday: isToday)
        }
    }

    private func loadTodayTasks() {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        let endOfToday = calendar.date(byAdding: .day, value: 1, to: startOfToday)!

        let descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate { task in
                task.isCompleted == false
            }
        )

        let allTasks = (try? modelContext.fetch(descriptor)) ?? []
        todayTasks = Array(allTasks.filter { task in
            guard let dueDate = task.dueDate else { return true }
            return dueDate >= startOfToday && dueDate < endOfToday
        }.prefix(3))
    }

    private func loadRecommendedPlaces() {
        let descriptor = FetchDescriptor<RuralPlace>(
            predicate: #Predicate { place in
                place.isSaved == false
            }
        )
        let places = (try? modelContext.fetch(descriptor)) ?? []
        recommendedPlaces = Array(places.shuffled().prefix(2))
    }

    func toggleTask(_ task: TaskItem) {
        task.isCompleted.toggle()
        task.completedAt = task.isCompleted ? Date() : nil
        try? modelContext.save()
        loadTodayTasks()
    }
}
