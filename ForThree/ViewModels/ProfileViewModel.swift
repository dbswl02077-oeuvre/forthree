import Foundation
import SwiftData
import SwiftUI

@Observable
final class ProfileViewModel {
    private var modelContext: ModelContext

    var profile: UserProfile?
    var totalRuralDays: Int = 0
    var completedTasks: Int = 0
    var savedPlaces: Int = 0
    var monthlyAchievementRate: Double = 0
    var monthCityDays: Int = 0
    var monthRuralDays: Int = 0
    var badges: [Badge] = []
    var notificationsEnabled: Bool = true

    struct Badge: Identifiable {
        let id = UUID()
        let emoji: String
        let title: String
        let description: String
        let isUnlocked: Bool
        let progressMessage: String?
    }

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadData()
    }

    func loadData() {
        loadProfile()
        loadStats()
        loadBadges()
    }

    private func loadProfile() {
        profile = try? modelContext.fetch(FetchDescriptor<UserProfile>()).first
    }

    private func loadStats() {
        // Rural days count
        let allEntries = (try? modelContext.fetch(FetchDescriptor<DayEntry>())) ?? []
        totalRuralDays = allEntries.filter { $0.mode == .rural }.count

        // Completed tasks
        let allTasks = (try? modelContext.fetch(FetchDescriptor<TaskItem>())) ?? []
        completedTasks = allTasks.filter(\.isCompleted).count

        // Saved places
        let allPlaces = (try? modelContext.fetch(FetchDescriptor<RuralPlace>())) ?? []
        savedPlaces = allPlaces.filter(\.isSaved).count

        // Monthly stats
        let calendar = Calendar.current
        let now = Date()
        guard let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: now)),
              let monthEnd = calendar.date(byAdding: .month, value: 1, to: monthStart) else { return }

        let monthEntries = allEntries.filter { $0.date >= monthStart && $0.date < monthEnd }

        monthRuralDays = monthEntries.filter { $0.mode == .rural }.count
        monthCityDays = monthEntries.filter { $0.mode == .city }.count

        let totalDaysInMonth = monthCityDays + monthRuralDays
        if totalDaysInMonth > 0 {
            let idealRatio = 3.0 / 7.0
            let actualRatio = Double(monthRuralDays) / Double(totalDaysInMonth)
            monthlyAchievementRate = min(1.0, actualRatio / idealRatio)
        }
    }

    private func loadBadges() {
        badges = [
            Badge(
                emoji: "🌱",
                title: "첫 농촌 방문",
                description: "첫 rural DayEntry 생성",
                isUnlocked: totalRuralDays >= 1,
                progressMessage: totalRuralDays >= 1 ? nil : "첫 농촌 방문을 해보세요"
            ),
            Badge(
                emoji: "🔥",
                title: "4주 연속 4+3 달성",
                description: "4주 연속 4+3 패턴 달성",
                isUnlocked: totalRuralDays >= 12,
                progressMessage: totalRuralDays >= 12 ? nil : "\(max(0, 12 - totalRuralDays))일 더 필요"
            ),
            Badge(
                emoji: "🗺",
                title: "장소 수집가",
                description: "저장 장소 5개 이상",
                isUnlocked: savedPlaces >= 5,
                progressMessage: savedPlaces >= 5 ? nil : "\(max(0, 5 - savedPlaces))곳 더 저장하세요"
            ),
            Badge(
                emoji: "✅",
                title: "할일 마스터",
                description: "할일 10개 완료",
                isUnlocked: completedTasks >= 10,
                progressMessage: completedTasks >= 10 ? nil : "\(max(0, 10 - completedTasks))개 더 완료하세요"
            ),
            Badge(
                emoji: "⭐",
                title: "프로 노마드",
                description: "농촌 30일 달성",
                isUnlocked: totalRuralDays >= 30,
                progressMessage: totalRuralDays >= 30 ? nil : "\(max(0, 30 - totalRuralDays))일 더 필요"
            )
        ]
    }

    func updateProfile(name: String? = nil, baseCity: String? = nil) {
        if let name { profile?.name = name }
        if let baseCity { profile?.baseCity = baseCity }
        try? modelContext.save()
    }
}
