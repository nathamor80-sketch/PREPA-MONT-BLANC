import SwiftUI
import SwiftData

struct OnboardingView: View {
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.modelContext) private var modelContext

    @State private var startDate: Date
    @State private var ascensionDate: Date
    @State private var weight: Double
    @State private var isGenerating = false

    init() {
        _startDate = State(initialValue: Calendar.current.startOfDay(for: .now))
        _ascensionDate = State(initialValue: Calendar.current.date(byAdding: .month, value: 16, to: .now) ?? .now)
        _weight = State(initialValue: 80)
    }

    private var monthsBetween: Int {
        Calendar.current.dateComponents([.month], from: startDate, to: ascensionDate).month ?? 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Bienvenue")
                            .font(.largeTitle.bold())
                        Text("Configurons ta préparation pour le Mont Blanc.")
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Date de début", systemImage: "flag.fill")
                            .font(.headline)
                        DatePicker("Date de début", selection: $startDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                    }
                    .cardStyle()

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Date de l'ascension", systemImage: "mountain.2.fill")
                            .font(.headline)
                        DatePicker("Date de l'ascension", selection: $ascensionDate, in: startDate..., displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                        Text("Durée du programme : \(monthsBetween) mois")
                            .font(.footnote)
                            .foregroundStyle(monthsBetween < 6 ? Color.statusMissed : .secondary)
                    }
                    .cardStyle()

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Poids actuel", systemImage: "scalemass.fill")
                            .font(.headline)
                        HStack {
                            Slider(value: $weight, in: 50...130, step: 0.5)
                            Text("\(weight, specifier: "%.1f") kg")
                                .monospacedDigit()
                                .frame(width: 70, alignment: .trailing)
                        }
                    }
                    .cardStyle()

                    Button(action: startProgram) {
                        if isGenerating {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Générer mon programme")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(monthsBetween < 1 || isGenerating)
                }
                .padding()
            }
            .background(Color.snowWhite)
        }
    }

    private func startProgram() {
        isGenerating = true
        settings.startDate = startDate
        settings.ascensionDate = ascensionDate
        settings.currentWeightKg = weight

        // Repart d'un calendrier propre à chaque (re)génération.
        try? modelContext.delete(model: WorkoutSession.self)

        let sessions = ProgramGenerator.generateSessions(startDate: startDate, ascensionDate: ascensionDate)
        for session in sessions {
            modelContext.insert(session)
        }
        try? modelContext.save()

        settings.onboardingCompleted = true
        isGenerating = false
    }
}

#Preview {
    OnboardingView()
        .environmentObject(SettingsStore())
        .modelContainer(for: [WorkoutSession.self], inMemory: true)
}
