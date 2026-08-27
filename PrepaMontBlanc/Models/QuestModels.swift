import Foundation
import SwiftData

/// Une quête bonus de la banque statique (voir QuestBank.swift).
struct Quest: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var details: String
    var category: QuestCategory
}

/// Statut journalier d'une quête bonus tirée au sort.
@Model
final class DailyQuestCompletion {
    @Attribute(.unique) var id: UUID
    var day: Date // normalisé à minuit
    var questID: String
    var isCompleted: Bool
    var completedAt: Date?

    init(id: UUID = UUID(), day: Date, questID: String, isCompleted: Bool = false, completedAt: Date? = nil) {
        self.id = id
        self.day = day
        self.questID = questID
        self.isCompleted = isCompleted
        self.completedAt = completedAt
    }
}

/// Progression de la quête du mois (dénivelé cumulé, distance cumulée, etc.).
@Model
final class MonthlyQuestProgress {
    @Attribute(.unique) var id: UUID
    var monthKey: String // "2026-08"
    var title: String
    var details: String
    var targetValue: Double
    var currentValue: Double
    var unit: String

    var progressRatio: Double {
        guard targetValue > 0 else { return 0 }
        return min(currentValue / targetValue, 1.0)
    }

    init(
        id: UUID = UUID(),
        monthKey: String,
        title: String,
        details: String,
        targetValue: Double,
        currentValue: Double = 0,
        unit: String
    ) {
        self.id = id
        self.monthKey = monthKey
        self.title = title
        self.details = details
        self.targetValue = targetValue
        self.currentValue = currentValue
        self.unit = unit
    }
}
