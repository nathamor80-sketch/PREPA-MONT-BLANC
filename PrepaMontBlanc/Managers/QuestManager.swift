import Foundation
import SwiftData

/// Aide à la création/lecture des quêtes journalières et du mois, et au calcul des
/// streaks / badges affichés dans QuestsView.
enum QuestManager {
    static func monthKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        return formatter.string(from: date)
    }

    static func monthLabel(for monthKey: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        guard let date = formatter.date(from: monthKey) else { return monthKey }
        let display = DateFormatter()
        display.dateFormat = "LLLL yyyy"
        display.locale = Locale(identifier: "fr_FR")
        return display.string(from: date).capitalized
    }

    /// Récupère (ou crée) la quête du mois courant pour la date donnée, en tenant
    /// compte du numéro de mois écoulé depuis le début du programme pour varier le thème.
    static func fetchOrCreateMonthlyQuest(for date: Date, startDate: Date, context: ModelContext) -> MonthlyQuestProgress {
        let key = monthKey(for: date)
        let descriptor = FetchDescriptor<MonthlyQuestProgress>(predicate: #Predicate { $0.monthKey == key })

        if let existing = (try? context.fetch(descriptor))?.first {
            return existing
        }

        let calendar = Calendar.current
        let monthsSinceStart = calendar.dateComponents([.month], from: calendar.startOfDay(for: startDate), to: date).month ?? 0
        let template = MonthlyQuestBank.template(forMonthIndex: max(0, monthsSinceStart))

        let daysInMonth = calendar.range(of: .day, in: .month, for: date)?.count ?? 30
        let scaledTarget = template.baseTarget30d * (Double(daysInMonth) / 30.0)

        let quest = MonthlyQuestProgress(
            monthKey: key,
            title: template.title,
            details: template.details,
            targetValue: scaledTarget.rounded(),
            unit: template.unit
        )
        context.insert(quest)
        return quest
    }

    /// Nombre de jours consécutifs (jusqu'à aujourd'hui inclus) où la quête du jour a été complétée.
    static func currentStreak(completions: [DailyQuestCompletion]) -> Int {
        let calendar = Calendar.current
        let doneDays = Set(completions.filter(\.isCompleted).map { calendar.startOfDay(for: $0.day) })

        var streak = 0
        var cursor = calendar.startOfDay(for: .now)
        while doneDays.contains(cursor) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return streak
    }

    static func totalCompleted(completions: [DailyQuestCompletion]) -> Int {
        completions.filter(\.isCompleted).count
    }

    /// Badges simples débloqués selon le nombre total de quêtes complétées.
    static func badges(totalCompleted: Int) -> [(title: String, icon: String, unlocked: Bool)] {
        let thresholds: [(Int, String, String)] = [
            (5, "Premier élan", "star.fill"),
            (15, "Régulier", "star.leadinghalf.filled"),
            (30, "Endurant", "flame.fill"),
            (60, "Aguerri", "medal.fill"),
            (100, "Prêt pour le sommet", "trophy.fill"),
        ]
        return thresholds.map { (threshold, title, icon) in
            (title, icon, totalCompleted >= threshold)
        }
    }
}
