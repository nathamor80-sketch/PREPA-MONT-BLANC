import SwiftUI
import SwiftData

@main
struct PrepaMontBlancApp: App {
    @StateObject private var settings = SettingsStore()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            WorkoutSession.self,
            SupplementLog.self,
            HydrationEntry.self,
            DailyQuestCompletion.self,
            MonthlyQuestProgress.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Impossible de créer le ModelContainer SwiftData : \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
        }
        .modelContainer(sharedModelContainer)
    }
}
