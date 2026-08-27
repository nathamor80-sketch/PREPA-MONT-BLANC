import SwiftUI
import SwiftData

struct HomeView: View {
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \WorkoutSession.date) private var allSessions: [WorkoutSession]
    @Query private var allSupplementLogs: [SupplementLog]
    @Query private var allHydrationEntries: [HydrationEntry]
    @Query private var allQuestCompletions: [DailyQuestCompletion]

    private let calendar = Calendar.current
    private var today: Date { calendar.startOfDay(for: .now) }

    private var todaySession: WorkoutSession? {
        WorkoutManager.session(on: today, in: allSessions)
    }

    private var todaySupplementLogs: [SupplementLog] {
        allSupplementLogs.filter { calendar.isDate($0.day, inSameDayAs: today) }
    }

    private var todayHydrationML: Int {
        allHydrationEntries.filter { calendar.isDate($0.day, inSameDayAs: today) }.reduce(0) { $0 + $1.amountML }
    }

    private var todayQuest: Quest {
        QuestBank.questForDate(today)
    }

    private var todayQuestCompletion: DailyQuestCompletion? {
        allQuestCompletions.first { calendar.isDate($0.day, inSameDayAs: today) }
    }

    private func ensureTodayQuestCompletionExists() {
        guard !allQuestCompletions.contains(where: { calendar.isDate($0.day, inSameDayAs: today) }) else { return }
        modelContext.insert(DailyQuestCompletion(day: today, questID: todayQuest.id))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    CountdownCard(daysRemaining: settings.daysRemaining, ascensionDate: settings.ascensionDate)

                    if let session = todaySession {
                        TodayWorkoutCard(session: session) {
                            WorkoutManager.postpone(session, in: allSessions)
                        }

                        if session.dayType != .rest, let completion = todayQuestCompletion {
                            QuestCard(quest: todayQuest, completion: completion)
                        }
                    } else {
                        Text("Aucun programme généré. Rends-toi dans Réglages pour en créer un.")
                            .foregroundStyle(.secondary)
                            .cardStyle()
                    }

                    HydrationCard(
                        currentML: todayHydrationML,
                        goalML: HydrationManager.dailyGoalML(for: todaySession)
                    ) { amount in
                        modelContext.insert(HydrationEntry(day: today, amountML: amount))
                    }

                    SupplementReminderCard(logs: todaySupplementLogs) { type in
                        toggleSupplement(type)
                    }
                }
                .padding()
            }
            .background(Color.snowWhite)
            .navigationTitle("Aujourd'hui")
        }
        .onAppear(perform: ensureTodayQuestCompletionExists)
    }

    private func toggleSupplement(_ type: SupplementType) {
        if let existing = todaySupplementLogs.first(where: { $0.type == type }) {
            existing.isTaken.toggle()
            existing.takenAt = existing.isTaken ? .now : nil
        } else {
            let log = SupplementLog(day: today, type: type, isTaken: true, takenAt: .now)
            modelContext.insert(log)
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(SettingsStore())
        .modelContainer(for: [WorkoutSession.self, SupplementLog.self, HydrationEntry.self, DailyQuestCompletion.self], inMemory: true)
}
