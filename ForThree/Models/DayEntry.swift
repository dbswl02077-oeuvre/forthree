import Foundation
import SwiftData

@Model
final class DayEntry {
    var id: UUID
    var date: Date
    var mode: DayMode
    var locationName: String?
    var note: String?
    var isManuallySet: Bool

    init(
        id: UUID = UUID(),
        date: Date,
        mode: DayMode,
        locationName: String? = nil,
        note: String? = nil,
        isManuallySet: Bool = false
    ) {
        self.id = id
        self.date = date
        self.mode = mode
        self.locationName = locationName
        self.note = note
        self.isManuallySet = isManuallySet
    }
}
