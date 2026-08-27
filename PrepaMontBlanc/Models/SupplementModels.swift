import Foundation
import SwiftData

@Model
final class SupplementLog {
    @Attribute(.unique) var id: UUID
    var day: Date // normalisé à minuit
    var typeRaw: String
    var isTaken: Bool
    var takenAt: Date?

    var type: SupplementType {
        get { SupplementType(rawValue: typeRaw) ?? .creatine }
        set { typeRaw = newValue.rawValue }
    }

    init(id: UUID = UUID(), day: Date, type: SupplementType, isTaken: Bool = false, takenAt: Date? = nil) {
        self.id = id
        self.day = day
        self.typeRaw = type.rawValue
        self.isTaken = isTaken
        self.takenAt = takenAt
    }
}
