import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query(sort: \WorkoutSession.date) private var allSessions: [WorkoutSession]
    @State private var displayedMonth: Date = Calendar.current.startOfDay(for: .now)
    @State private var selectedDate: Date?

    private var monthLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: displayedMonth).capitalized
    }

    private var selectedSession: WorkoutSession? {
        guard let selectedDate else { return nil }
        return WorkoutManager.session(on: selectedDate, in: allSessions)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                HStack {
                    Button { changeMonth(by: -1) } label: { Image(systemName: "chevron.left") }
                    Spacer()
                    Text(monthLabel).font(.headline)
                    Spacer()
                    Button { changeMonth(by: 1) } label: { Image(systemName: "chevron.right") }
                }
                .padding(.horizontal)

                MonthGridView(monthDate: displayedMonth, sessions: allSessions) { day in
                    selectedDate = day
                }
                .padding(.horizontal)

                legend

                Spacer()
            }
            .padding(.top)
            .background(Color.snowWhite)
            .navigationTitle("Calendrier")
            .navigationDestination(item: $selectedDate) { _ in
                if let session = selectedSession {
                    DayDetailView(session: session, allSessions: allSessions)
                }
            }
        }
    }

    private var legend: some View {
        HStack(spacing: 16) {
            legendItem(color: .statusDone, label: "Fait")
            legendItem(color: .glacierBlueLight, label: "À faire")
            legendItem(color: .stoneGray, label: "Repos")
            legendItem(color: .statusMissed, label: "Raté")
        }
        .padding(.horizontal)
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
    }

    private func changeMonth(by value: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: value, to: displayedMonth) {
            displayedMonth = newMonth
        }
    }
}

#Preview {
    CalendarView()
        .modelContainer(for: [WorkoutSession.self], inMemory: true)
}
