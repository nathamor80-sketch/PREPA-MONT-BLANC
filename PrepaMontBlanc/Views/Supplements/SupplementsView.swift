import SwiftUI
import SwiftData

struct SupplementsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SupplementLog.day, order: .reverse) private var allLogs: [SupplementLog]

    private let calendar = Calendar.current
    private var today: Date { calendar.startOfDay(for: .now) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(SupplementType.allCases) { type in
                        SupplementRowView(
                            type: type,
                            isTaken: isTaken(type),
                            streak: streak(for: type),
                            reminderMinutes: settings.reminderMinutes(for: type),
                            onToggle: { toggle(type) },
                            onTimeChange: { minutes in
                                settings.setReminderMinutes(minutes, for: type)
                                NotificationManager.scheduleDailySupplementReminders(settings: settings)
                            }
                        )
                    }
                }
                .padding()
            }
            .background(Color.snowWhite)
            .navigationTitle("Compléments")
        }
    }

    private func logsForType(_ type: SupplementType) -> [SupplementLog] {
        allLogs.filter { $0.type == type }
    }

    private func isTaken(_ type: SupplementType) -> Bool {
        logsForType(type).first { calendar.isDate($0.day, inSameDayAs: today) }?.isTaken ?? false
    }

    private func toggle(_ type: SupplementType) {
        if let existing = logsForType(type).first(where: { calendar.isDate($0.day, inSameDayAs: today) }) {
            existing.isTaken.toggle()
            existing.takenAt = existing.isTaken ? .now : nil
        } else {
            modelContext.insert(SupplementLog(day: today, type: type, isTaken: true, takenAt: .now))
        }
    }

    private func streak(for type: SupplementType) -> Int {
        let takenDays = Set(logsForType(type).filter(\.isTaken).map { calendar.startOfDay(for: $0.day) })
        var streak = 0
        var cursor = today
        while takenDays.contains(cursor) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return streak
    }
}

#Preview {
    SupplementsView()
        .environmentObject(SettingsStore())
        .modelContainer(for: [SupplementLog.self], inMemory: true)
}
