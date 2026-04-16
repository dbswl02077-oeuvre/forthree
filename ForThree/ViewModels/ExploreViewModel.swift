import Foundation
import SwiftData
import SwiftUI

@Observable
final class ExploreViewModel {
    private var modelContext: ModelContext

    var searchText = ""
    var selectedCategory: PlaceCategory? = nil
    var places: [RuralPlace] = []

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadPlaces()
    }

    func loadPlaces() {
        let descriptor = FetchDescriptor<RuralPlace>(
            sortBy: [SortDescriptor(\.rating, order: .reverse)]
        )
        var allPlaces = (try? modelContext.fetch(descriptor)) ?? []

        if let category = selectedCategory {
            allPlaces = allPlaces.filter { $0.category == category }
        }

        if !searchText.isEmpty {
            let query = searchText.lowercased()
            allPlaces = allPlaces.filter {
                $0.name.lowercased().contains(query) ||
                $0.address.lowercased().contains(query)
            }
        }

        places = allPlaces
    }

    func toggleSaved(_ place: RuralPlace) {
        place.isSaved.toggle()
        try? modelContext.save()
        loadPlaces()
    }

    func resetFilters() {
        searchText = ""
        selectedCategory = nil
        loadPlaces()
    }
}
