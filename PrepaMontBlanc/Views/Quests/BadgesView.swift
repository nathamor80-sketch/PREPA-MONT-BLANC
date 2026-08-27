import SwiftUI

struct BadgesView: View {
    let totalCompleted: Int
    let currentStreak: Int

    private var badges: [(title: String, icon: String, unlocked: Bool)] {
        QuestManager.badges(totalCompleted: totalCompleted)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Historique", systemImage: "chart.bar.fill")
                    .font(.headline)
                Spacer()
                Label("\(currentStreak) j. de suite", systemImage: "flame.fill")
                    .font(.caption)
                    .foregroundStyle(Color.summitOrange)
            }

            Text("\(totalCompleted) quêtes bonus complétées au total")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                ForEach(badges, id: \.title) { badge in
                    VStack(spacing: 6) {
                        Image(systemName: badge.icon)
                            .font(.title2)
                            .foregroundStyle(badge.unlocked ? Color.summitOrange : Color.stoneGrayLight)
                        Text(badge.title)
                            .font(.caption2)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(badge.unlocked ? .primary : .secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .cardStyle()
    }
}
