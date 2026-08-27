import Foundation

/// Calcule l'objectif d'hydratation du jour selon l'effort prévu.
enum HydrationManager {
    private static let baseGoalML = 2900 // milieu de la fourchette 2.8-3L
    private static let trainingBonusML = 750 // milieu de la fourchette +500ml à +1L

    static func dailyGoalML(for session: WorkoutSession?) -> Int {
        guard let session, session.dayType != .rest else {
            return baseGoalML
        }

        if session.dayType == .longOuting {
            let hours = Double(session.estimatedDurationMinutes) / 60.0
            return baseGoalML + Int(hours * 500)
        }

        return baseGoalML + trainingBonusML
    }
}
