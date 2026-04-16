import Foundation
import SwiftData

@Model
final class RuralPlace {
    var id: UUID
    var name: String
    var category: PlaceCategory
    var address: String
    var latitude: Double
    var longitude: Double
    var hasWifi: Bool
    var wifiSpeedMbps: Int?
    var hasPowerOutlet: Bool
    var isQuiet: Bool
    var hasParking: Bool
    var priceRange: PriceRange
    var rating: Double
    var reviewCount: Int
    var isSaved: Bool
    var imageURLs: [String]
    var distanceFromCityKm: Double?

    init(
        id: UUID = UUID(),
        name: String,
        category: PlaceCategory,
        address: String,
        latitude: Double,
        longitude: Double,
        hasWifi: Bool = true,
        wifiSpeedMbps: Int? = nil,
        hasPowerOutlet: Bool = true,
        isQuiet: Bool = true,
        hasParking: Bool = false,
        priceRange: PriceRange = .mid,
        rating: Double = 4.0,
        reviewCount: Int = 0,
        isSaved: Bool = false,
        imageURLs: [String] = [],
        distanceFromCityKm: Double? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.hasWifi = hasWifi
        self.wifiSpeedMbps = wifiSpeedMbps
        self.hasPowerOutlet = hasPowerOutlet
        self.isQuiet = isQuiet
        self.hasParking = hasParking
        self.priceRange = priceRange
        self.rating = rating
        self.reviewCount = reviewCount
        self.isSaved = isSaved
        self.imageURLs = imageURLs
        self.distanceFromCityKm = distanceFromCityKm
    }
}
