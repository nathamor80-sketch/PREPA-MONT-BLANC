import SwiftUI

struct QuestCard: View {
    let quest: Quest
    @Bindable var completion: DailyQuestCompletion

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: quest.category.icon)
                .font(.title3)
                .foregroundStyle(Color.summitOrange)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text("Quête du jour")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(quest.title)
                    .font(.headline)
                Text(quest.details)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                completion.isCompleted.toggle()
                completion.completedAt = completion.isCompleted ? .now : nil
            } label: {
                Image(systemName: completion.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(completion.isCompleted ? Color.statusDone : Color.secondary)
            }
            .buttonStyle(.plain)
        }
        .cardStyle()
    }
}
