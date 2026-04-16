import Foundation
import SwiftData

@Model
final class TaskItem {
    var id: UUID
    var title: String
    var mode: DayMode?
    var dueDate: Date?
    var priority: Priority
    var isCompleted: Bool
    var completedAt: Date?
    var note: String?

    init(
        id: UUID = UUID(),
        title: String,
        mode: DayMode? = nil,
        dueDate: Date? = nil,
        priority: Priority = .medium,
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        note: String? = nil
    ) {
        self.id = id
        self.title = title
        self.mode = mode
        self.dueDate = dueDate
        self.priority = priority
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.note = note
    }
}
