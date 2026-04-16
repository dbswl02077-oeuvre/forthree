import Foundation
import SwiftData
import SwiftUI

@Observable
final class TaskViewModel {
    private var modelContext: ModelContext

    var filterMode: FilterMode = .all
    var todayTasks: [TaskItem] = []
    var thisWeekTasks: [TaskItem] = []
    var laterTasks: [TaskItem] = []
    var completedCount: Int = 0
    var totalCount: Int = 0
    var showAddSheet = false

    enum FilterMode: String, CaseIterable {
        case city = "🏙 도시"
        case rural = "🌿 농촌"
        case all = "전체"
    }

    private let calendar = Calendar.current

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadTasks()
    }

    func loadTasks() {
        let descriptor = FetchDescriptor<TaskItem>(
            sortBy: [SortDescriptor(\.dueDate)]
        )
        let allTasks = ((try? modelContext.fetch(descriptor)) ?? [])
            .sorted { !$0.isCompleted && $1.isCompleted }

        let filtered: [TaskItem]
        switch filterMode {
        case .city:
            filtered = allTasks.filter { $0.mode == .city }
        case .rural:
            filtered = allTasks.filter { $0.mode == .rural }
        case .all:
            filtered = allTasks
        }

        totalCount = filtered.count
        completedCount = filtered.filter(\.isCompleted).count

        let startOfToday = calendar.startOfDay(for: Date())
        let endOfToday = calendar.date(byAdding: .day, value: 1, to: startOfToday)!
        let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfToday)!

        todayTasks = filtered.filter { task in
            guard let due = task.dueDate else { return false }
            return due >= startOfToday && due < endOfToday
        }

        thisWeekTasks = filtered.filter { task in
            guard let due = task.dueDate else { return false }
            return due >= endOfToday && due < endOfWeek
        }

        laterTasks = filtered.filter { task in
            if let due = task.dueDate {
                return due >= endOfWeek
            }
            return true
        }
    }

    func toggleTask(_ task: TaskItem) {
        task.isCompleted.toggle()
        task.completedAt = task.isCompleted ? Date() : nil
        try? modelContext.save()
        loadTasks()
    }

    func deleteTask(_ task: TaskItem) {
        modelContext.delete(task)
        try? modelContext.save()
        loadTasks()
    }

    func addTask(title: String, mode: DayMode?, dueDate: Date?, priority: Priority, note: String?) {
        let task = TaskItem(
            title: title,
            mode: mode,
            dueDate: dueDate,
            priority: priority,
            note: note?.isEmpty == true ? nil : note
        )
        modelContext.insert(task)
        try? modelContext.save()
        loadTasks()
    }

    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }
}
