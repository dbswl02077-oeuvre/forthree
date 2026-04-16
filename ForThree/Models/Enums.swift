import Foundation

enum DayMode: String, Codable, CaseIterable {
    case city
    case rural

    var label: String {
        switch self {
        case .city: return "도시"
        case .rural: return "농촌"
        }
    }

    var emoji: String {
        switch self {
        case .city: return "🏙"
        case .rural: return "🌿"
        }
    }
}

enum Priority: String, Codable, CaseIterable {
    case high
    case medium
    case low

    var label: String {
        switch self {
        case .high: return "높음"
        case .medium: return "보통"
        case .low: return "낮음"
        }
    }

    var dot: String {
        switch self {
        case .high: return "🔴"
        case .medium: return "🟡"
        case .low: return "🟢"
        }
    }

    var sortOrder: Int {
        switch self {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }
}

enum PlaceCategory: String, Codable, CaseIterable {
    case coworking
    case accommodation
    case cafe
    case experience
    case restaurant
    case camping

    var label: String {
        switch self {
        case .coworking: return "코워킹"
        case .accommodation: return "숙소"
        case .cafe: return "카페"
        case .experience: return "체험"
        case .restaurant: return "식당"
        case .camping: return "캠핑"
        }
    }

    var emoji: String {
        switch self {
        case .coworking: return "💻"
        case .accommodation: return "🏡"
        case .cafe: return "☕"
        case .experience: return "🌾"
        case .restaurant: return "🍽"
        case .camping: return "🏕"
        }
    }
}

enum PriceRange: String, Codable, CaseIterable {
    case free
    case low
    case mid
    case high

    var label: String {
        switch self {
        case .free: return "무료"
        case .low: return "₩"
        case .mid: return "₩₩"
        case .high: return "₩₩₩"
        }
    }
}
