import Foundation
import SwiftData

@Model
final class HydrationEntry {
    @Attribute(.unique) var id: UUID
    var day: Date // normalisé à minuit
    var amountML: Int
    var timestamp: Date

    init(id: UUID = UUID(), day: Date, amountML: Int, timestamp: Date = .now) {
        self.id = id
        self.day = day
        self.amountML = amountML
        self.timestamp = timestamp
    }
}
