import SwiftUI
import SwiftData

struct SettingsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.modelContext) private var modelContext
    @State private var showRegenerateConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Objectif") {
                    DatePicker("Date de début", selection: $settings.startDate, displayedComponents: .date)
                    DatePicker("Date de l'ascension", selection: $settings.ascensionDate, in: settings.startDate..., displayedComponents: .date)
                }

                Section("Profil") {
                    HStack {
                        Text("Poids actuel")
                        Spacer()
                        Text("\(settings.currentWeightKg, specifier: "%.1f") kg")
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $settings.currentWeightKg, in: 50...130, step: 0.5)
                }

                Section("Notifications") {
                    Toggle("Rappels activés", isOn: $settings.notificationsEnabled)
                        .onChange(of: settings.notificationsEnabled) { _, _ in
                            NotificationManager.scheduleDailySupplementReminders(settings: settings)
                            NotificationManager.scheduleHydrationReminders(settings: settings)
                        }
                }

                Section {
                    Button("Régénérer le programme d'entraînement", role: .destructive) {
                        showRegenerateConfirmation = true
                    }
                } footer: {
                    Text("Recrée le calendrier complet à partir des dates ci-dessus. L'historique des compléments, de l'hydratation et des quêtes est conservé.")
                }
            }
            .navigationTitle("Réglages")
            .confirmationDialog(
                "Régénérer le programme ?",
                isPresented: $showRegenerateConfirmation,
                titleVisibility: .visible
            ) {
                Button("Régénérer", role: .destructive, action: regenerateProgram)
                Button("Annuler", role: .cancel) {}
            } message: {
                Text("Toutes les séances existantes (faites ou non) seront remplacées par un nouveau calendrier.")
            }
        }
    }

    private func regenerateProgram() {
        try? modelContext.delete(model: WorkoutSession.self)
        let sessions = ProgramGenerator.generateSessions(startDate: settings.startDate, ascensionDate: settings.ascensionDate)
        for session in sessions {
            modelContext.insert(session)
        }
        try? modelContext.save()
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsStore())
        .modelContainer(for: [WorkoutSession.self], inMemory: true)
}
