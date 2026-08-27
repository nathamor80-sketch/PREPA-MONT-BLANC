import Foundation
import UserNotifications

/// Toutes les notifications locales de l'app : compléments et rappels d'hydratation.
/// Aucune donnée ne quitte l'appareil, tout passe par UNUserNotificationCenter.
enum NotificationManager {
    private static let supplementIDPrefix = "supplement."
    private static let electrolytesTodayID = "supplement.electrolytes.today"
    private static let hydrationMiddayID = "hydration.midday"
    private static let hydrationEveningID = "hydration.evening"

    static func requestAuthorization(completion: ((Bool) -> Void)? = nil) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { completion?(granted) }
        }
    }

    /// Planifie les rappels quotidiens répétés pour créatine, magnésium et oméga-3
    /// (les électrolytes sont gérés séparément, jour par jour, cf. `updateElectrolytesReminder`).
    static func scheduleDailySupplementReminders(settings: SettingsStore) {
        let center = UNUserNotificationCenter.current()

        for type in SupplementType.allCases where !type.isConditional {
            let identifier = supplementIDPrefix + type.rawValue
            center.removePendingNotificationRequests(withIdentifiers: [identifier])

            guard settings.notificationsEnabled else { continue }

            let minutes = settings.reminderMinutes(for: type)
            var dateComponents = DateComponents()
            dateComponents.hour = minutes / 60
            dateComponents.minute = minutes % 60

            let content = UNMutableNotificationContent()
            content.title = "Prépa Mont Blanc"
            content.body = "N'oublie pas ta prise de \(type.displayName.lowercased())."
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            center.add(request)
        }
    }

    /// Les électrolytes ne sont rappelés que les jours d'effort > 1h30 : à appeler
    /// chaque fois que la séance du jour est connue (lancement de l'app, changement de jour).
    static func updateElectrolytesReminder(for session: WorkoutSession?, settings: SettingsStore) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [electrolytesTodayID])

        guard settings.notificationsEnabled,
              let session,
              session.estimatedDurationMinutes > 90 else {
            return
        }

        let minutes = settings.reminderMinutes(for: .electrolytes)
        var dateComponents = Calendar.current.dateComponents([.year, .month, .day], from: .now)
        dateComponents.hour = minutes / 60
        dateComponents.minute = minutes % 60

        // Si l'heure est déjà passée aujourd'hui, pas de notification pour aujourd'hui.
        guard let triggerDate = Calendar.current.date(from: dateComponents), triggerDate > .now else { return }

        let content = UNMutableNotificationContent()
        content.title = "Prépa Mont Blanc"
        content.body = "Séance longue aujourd'hui : pense aux électrolytes."
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(identifier: electrolytesTodayID, content: content, trigger: trigger)
        center.add(request)
    }

    static func scheduleHydrationReminders(settings: SettingsStore) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [hydrationMiddayID, hydrationEveningID])

        guard settings.notificationsEnabled else { return }

        addHydrationReminder(id: hydrationMiddayID, hour: 14, minute: 0, body: "Pense à boire de l'eau régulièrement.", center: center)
        addHydrationReminder(id: hydrationEveningID, hour: 19, minute: 0, body: "Vérifie ton objectif d'hydratation du jour.", center: center)
    }

    private static func addHydrationReminder(id: String, hour: Int, minute: Int, body: String, center: UNUserNotificationCenter) {
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let content = UNMutableNotificationContent()
        content.title = "Prépa Mont Blanc"
        content.body = body
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        center.add(request)
    }

    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
