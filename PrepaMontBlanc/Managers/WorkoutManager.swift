import Foundation
import SwiftData

/// Logique de report d'une séance : on échange sa date avec la prochaine séance qui
/// n'est pas un jour de repos, pour ne perdre aucun contenu du programme.
enum WorkoutManager {
    static func postpone(_ session: WorkoutSession, in allSessions: [WorkoutSession]) {
        guard !session.isRestDay else { return }

        let candidates = allSessions
            .filter { $0.date > session.date && !$0.isRestDay && $0.id != session.id }
            .sorted { $0.date < $1.date }

        guard let next = candidates.first else { return }

        let originalDate = session.date
        session.date = next.date
        next.date = originalDate
        session.isPostponed = true
    }

    static func session(on date: Date, in sessions: [WorkoutSession]) -> WorkoutSession? {
        let calendar = Calendar.current
        return sessions.first { calendar.isDate($0.date, inSameDayAs: date) }
    }
}
