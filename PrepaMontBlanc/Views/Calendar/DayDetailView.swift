import SwiftUI

struct DayDetailView: View {
    @Bindable var session: WorkoutSession
    var allSessions: [WorkoutSession]

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE d MMMM yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: session.date).capitalized
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(dateLabel)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                TodayWorkoutCard(session: session) {
                    WorkoutManager.postpone(session, in: allSessions)
                }
            }
            .padding()
        }
        .background(Color.snowWhite)
        .navigationTitle(session.dayType.displayName)
        .navigationBarTitleDisplayMode(.inline)
    }
}
