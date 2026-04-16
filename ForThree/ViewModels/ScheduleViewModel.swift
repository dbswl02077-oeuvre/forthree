import Foundation
import SwiftData
import SwiftUI

@Observable
final class ScheduleViewModel {
    private var modelContext: ModelContext

    var currentWeekStart: Date
    var currentMonth: Date
    var viewMode: ViewMode = .weekly
    var weekEntries: [(date: Date, mode: DayMode, note: String?, entry: DayEntry?)] = []
    var monthDays: [MonthDay] = []
    var selectedDayEntry: SelectedDay?
    var ruralDays: [Int] = [5, 6, 0]

    enum ViewMode: String, CaseIterable {
        case weekly = "주간"
        case monthly = "월간"
    }

    struct MonthDay: Identifiable {
        let id = UUID()
        let date: Date?
        let mode: DayMode?
        let isCurrentMonth: Bool
    }

    struct SelectedDay: Identifiable {
        let id = UUID()
        let date: Date
        var mode: DayMode
        var note: String
        var existingEntry: DayEntry?
    }

    private let calendar = Calendar.current

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        let today = Calendar.current.startOfDay(for: Date())
        self.currentWeekStart = Calendar.current.date(from: Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today))!
        self.currentMonth = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: today))!
        loadProfile()
        loadWeekEntries()
        loadMonthDays()
    }

    private func loadProfile() {
        if let profile = try? modelContext.fetch(FetchDescriptor<UserProfile>()).first {
            ruralDays = profile.defaultRuralDays
        }
    }

    func loadWeekEntries() {
        weekEntries = (0..<7).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: currentWeekStart) else { return nil }
            let entry = fetchEntry(for: date)
            let weekday = calendar.component(.weekday, from: date) - 1
            let mode = entry?.mode ?? (ruralDays.contains(weekday) ? .rural : .city)
            return (date: date, mode: mode, note: entry?.note, entry: entry)
        }
    }

    func loadMonthDays() {
        guard let monthRange = calendar.range(of: .day, in: .month, for: currentMonth) else { return }
        let firstWeekday = calendar.component(.weekday, from: currentMonth) - 1

        var days: [MonthDay] = []

        for _ in 0..<firstWeekday {
            days.append(MonthDay(date: nil, mode: nil, isCurrentMonth: false))
        }

        for day in monthRange {
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: currentMonth) else { continue }
            let entry = fetchEntry(for: date)
            let weekday = calendar.component(.weekday, from: date) - 1
            let mode = entry?.mode ?? (ruralDays.contains(weekday) ? .rural : .city)
            days.append(MonthDay(date: date, mode: mode, isCurrentMonth: true))
        }

        monthDays = days
    }

    private func fetchEntry(for date: Date) -> DayEntry? {
        let start = calendar.startOfDay(for: date)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return nil }
        var descriptor = FetchDescriptor<DayEntry>(
            predicate: #Predicate { entry in
                entry.date >= start && entry.date < end
            }
        )
        descriptor.fetchLimit = 1
        return try? modelContext.fetch(descriptor).first
    }

    func moveWeek(by offset: Int) {
        guard let newStart = calendar.date(byAdding: .weekOfYear, value: offset, to: currentWeekStart) else { return }
        currentWeekStart = newStart
        loadWeekEntries()
    }

    func moveMonth(by offset: Int) {
        guard let newMonth = calendar.date(byAdding: .month, value: offset, to: currentMonth) else { return }
        currentMonth = newMonth
        loadMonthDays()
    }

    func selectDay(_ date: Date) {
        let entry = fetchEntry(for: date)
        let weekday = calendar.component(.weekday, from: date) - 1
        let defaultMode = ruralDays.contains(weekday) ? DayMode.rural : DayMode.city
        selectedDayEntry = SelectedDay(
            date: date,
            mode: entry?.mode ?? defaultMode,
            note: entry?.note ?? "",
            existingEntry: entry
        )
    }

    func saveDayEntry() {
        guard var selected = selectedDayEntry else { return }
        if let existing = selected.existingEntry {
            existing.mode = selected.mode
            existing.note = selected.note.isEmpty ? nil : selected.note
            existing.isManuallySet = true
        } else {
            let entry = DayEntry(
                date: calendar.startOfDay(for: selected.date),
                mode: selected.mode,
                note: selected.note.isEmpty ? nil : selected.note,
                isManuallySet: true
            )
            modelContext.insert(entry)
        }
        try? modelContext.save()
        selectedDayEntry = nil
        loadWeekEntries()
        loadMonthDays()
    }

    var weekRangeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd"
        let start = formatter.string(from: currentWeekStart)
        guard let end = calendar.date(byAdding: .day, value: 6, to: currentWeekStart) else { return start }
        formatter.dateFormat = "MM.dd"
        return "\(start) ~ \(formatter.string(from: end))"
    }

    var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월"
        return formatter.string(from: currentMonth)
    }
}
