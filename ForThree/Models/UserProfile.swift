import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var name: String
    var baseCity: String
    var defaultRuralDays: [Int]
    var ruralPreferenceTags: [String]
    var achievements: [String]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        baseCity: String = "서울",
        defaultRuralDays: [Int] = [5, 6, 0],
        ruralPreferenceTags: [String] = [],
        achievements: [String] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.baseCity = baseCity
        self.defaultRuralDays = defaultRuralDays
        self.ruralPreferenceTags = ruralPreferenceTags
        self.achievements = achievements
        self.createdAt = createdAt
    }
}
