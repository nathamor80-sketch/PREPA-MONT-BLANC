import SwiftUI
import SwiftData

struct QuestsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkoutSession.date) private var allSessions: [WorkoutSession]
    @Query private var allQuestCompletions: [DailyQuestCompletion]
    @Query private var allMonthlyQuests: [MonthlyQuestProgress]

    private let calendar = Calendar.current
    private var today: Date { calendar.startOfDay(for: .now) }
    private var todayQuest: Quest { QuestBank.questForDate(today) }

    private var todayCompletion: DailyQuestCompletion? {
        allQuestCompletions.first { calendar.isDate($0.day, inSameDayAs: today) }
    }

    private var isTodayRestDay: Bool {
        WorkoutManager.session(on: today, in: allSessions)?.isRestDay ?? false
    }

    private var monthlyQuest: MonthlyQuestProgress? {
        let key = QuestManager.monthKey(for: today)
        return allMonthlyQuests.first { $0.monthKey == key }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if isTodayRestDay {
                        Text("Jour de repos : pas de quête bonus aujourd'hui, profite pour bien récupérer.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .cardStyle()
                    } else if let completion = todayCompletion {
                        QuestCard(quest: todayQuest, completion: completion)
                    }

                    if let monthlyQuest {
                        monthlyQuestCard(monthlyQuest)
                    }

                    BadgesView(
                        totalCompleted: QuestManager.totalCompleted(completions: allQuestCompletions),
                        currentStreak: QuestManager.currentStreak(completions: allQuestCompletions)
                    )
                }
                .padding()
            }
            .background(Color.snowWhite)
            .navigationTitle("Quêtes")
        }
        .onAppear(perform: ensureTodayEntriesExist)
    }

    private func monthlyQuestCard(_ quest: MonthlyQuestProgress) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Quête du mois · \(QuestManager.monthLabel(for: quest.monthKey))", systemImage: "trophy.fill")
                .font(.headline)
                .foregroundStyle(Color.summitOrange)

            Text(quest.title).font(.subheadline.weight(.semibold))
            Text(quest.details).font(.footnote).foregroundStyle(.secondary)

            ProgressView(value: quest.progressRatio)
                .tint(.summitOrange)

            Text("\(Int(quest.currentValue)) / \(Int(quest.targetValue)) \(quest.unit)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)

            Stepper(
                "Ajouter une progression",
                onIncrement: { addProgress(to: quest, delta: quest.targetValue * 0.05) },
                onDecrement: { addProgress(to: quest, delta: -quest.targetValue * 0.05) }
            )
            .font(.caption)
        }
        .cardStyle()
    }

    private func addProgress(to quest: MonthlyQuestProgress, delta: Double) {
        quest.currentValue = max(0, min(quest.targetValue, quest.currentValue + delta))
    }

    private func ensureTodayEntriesExist() {
        if !allQuestCompletions.contains(where: { calendar.isDate($0.day, inSameDayAs: today) }) {
            modelContext.insert(DailyQuestCompletion(day: today, questID: todayQuest.id))
        }
        let key = QuestManager.monthKey(for: today)
        if !allMonthlyQuests.contains(where: { $0.monthKey == key }) {
            _ = QuestManager.fetchOrCreateMonthlyQuest(for: today, startDate: settings.startDate, context: modelContext)
        }
    }
}

#Preview {
    QuestsView()
        .environmentObject(SettingsStore())
        .modelContainer(for: [WorkoutSession.self, DailyQuestCompletion.self, MonthlyQuestProgress.self], inMemory: true)
}
