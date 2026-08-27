import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkoutSession.date) private var sessions: [WorkoutSession]

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Aujourd'hui", systemImage: "sun.max.fill") }

            CalendarView()
                .tabItem { Label("Calendrier", systemImage: "calendar") }

            SupplementsView()
                .tabItem { Label("Compléments", systemImage: "pills.fill") }

            QuestsView()
                .tabItem { Label("Quêtes", systemImage: "flag.checkered") }

            SettingsView()
                .tabItem { Label("Réglages", systemImage: "gearshape.fill") }
        }
        .tint(.glacierBlue)
        .fullScreenCover(isPresented: .constant(!settings.onboardingCompleted)) {
            OnboardingView()
        }
        .onAppear(perform: refreshNotificationsIfNeeded)
        .onChange(of: settings.onboardingCompleted) { _, completed in
            if completed { refreshNotificationsIfNeeded() }
        }
    }

    private func refreshNotificationsIfNeeded() {
        guard settings.onboardingCompleted else { return }
        NotificationManager.requestAuthorization { granted in
            guard granted else { return }
            NotificationManager.scheduleDailySupplementReminders(settings: settings)
            NotificationManager.scheduleHydrationReminders(settings: settings)
            let today = Calendar.current.startOfDay(for: .now)
            let todaySession = sessions.first { Calendar.current.isDate($0.date, inSameDayAs: today) }
            NotificationManager.updateElectrolytesReminder(for: todaySession, settings: settings)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(SettingsStore())
        .modelContainer(for: [WorkoutSession.self, SupplementLog.self, HydrationEntry.self, DailyQuestCompletion.self, MonthlyQuestProgress.self], inMemory: true)
}
