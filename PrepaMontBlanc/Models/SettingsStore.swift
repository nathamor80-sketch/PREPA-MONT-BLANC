import Foundation
import Combine

/// Réglages utilisateur simples, persistés dans UserDefaults (pas besoin de SwiftData ici).
final class SettingsStore: ObservableObject {
    private let defaults: UserDefaults

    @Published var startDate: Date {
        didSet { defaults.set(startDate, forKey: Keys.startDate) }
    }
    @Published var ascensionDate: Date {
        didSet { defaults.set(ascensionDate, forKey: Keys.ascensionDate) }
    }
    @Published var currentWeightKg: Double {
        didSet { defaults.set(currentWeightKg, forKey: Keys.weight) }
    }
    @Published var notificationsEnabled: Bool {
        didSet { defaults.set(notificationsEnabled, forKey: Keys.notificationsEnabled) }
    }
    @Published var onboardingCompleted: Bool {
        didSet { defaults.set(onboardingCompleted, forKey: Keys.onboardingCompleted) }
    }
    /// Heures de rappel personnalisées par complément, en minutes depuis minuit.
    @Published var supplementReminderMinutes: [String: Int] {
        didSet {
            if let data = try? JSONEncoder().encode(supplementReminderMinutes) {
                defaults.set(data, forKey: Keys.supplementTimes)
            }
        }
    }

    private enum Keys {
        static let startDate = "settings.startDate"
        static let ascensionDate = "settings.ascensionDate"
        static let weight = "settings.weight"
        static let notificationsEnabled = "settings.notificationsEnabled"
        static let onboardingCompleted = "settings.onboardingCompleted"
        static let supplementTimes = "settings.supplementTimes"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let calendar = Calendar.current
        let defaultStart = calendar.startOfDay(for: .now)
        let defaultAscension = calendar.date(byAdding: .month, value: 16, to: defaultStart) ?? defaultStart

        self.startDate = defaults.object(forKey: Keys.startDate) as? Date ?? defaultStart
        self.ascensionDate = defaults.object(forKey: Keys.ascensionDate) as? Date ?? defaultAscension
        self.currentWeightKg = defaults.object(forKey: Keys.weight) as? Double ?? 80.0
        self.notificationsEnabled = defaults.object(forKey: Keys.notificationsEnabled) as? Bool ?? true
        self.onboardingCompleted = defaults.object(forKey: Keys.onboardingCompleted) as? Bool ?? false

        if let data = defaults.data(forKey: Keys.supplementTimes),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            self.supplementReminderMinutes = decoded
        } else {
            var defaultTimes: [String: Int] = [:]
            for type in SupplementType.allCases {
                defaultTimes[type.rawValue] = type.defaultReminderMinutes
            }
            self.supplementReminderMinutes = defaultTimes
        }
    }

    func reminderMinutes(for type: SupplementType) -> Int {
        supplementReminderMinutes[type.rawValue] ?? type.defaultReminderMinutes
    }

    func setReminderMinutes(_ minutes: Int, for type: SupplementType) {
        supplementReminderMinutes[type.rawValue] = minutes
    }

    var daysRemaining: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let target = calendar.startOfDay(for: ascensionDate)
        return calendar.dateComponents([.day], from: today, to: target).day ?? 0
    }

    /// Réinitialise l'app comme au premier lancement (utilisé par Réglages > régénérer le programme).
    func resetOnboarding() {
        onboardingCompleted = false
    }
}
