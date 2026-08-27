import SwiftUI

struct TodayWorkoutCard: View {
    @Bindable var session: WorkoutSession
    var onPostpone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: session.dayType.icon)
                    .font(.title2)
                    .foregroundStyle(session.dayType.color)
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.title)
                        .font(.title3.bold())
                    Text("Phase \(session.phase.rawValue) · Semaine \(session.weekIndex)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if session.estimatedDurationMinutes > 0 {
                    Label("\(session.estimatedDurationMinutes) min", systemImage: "clock")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Text(session.sessionDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if !session.exercises.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(session.exercises) { exercise in
                        ExerciseRowView(exercise: exercise)
                    }
                }
            }

            if !session.isRestDay {
                HStack(spacing: 12) {
                    Button {
                        session.isPostponed = false
                        session.isCompleted.toggle()
                        session.completedDate = session.isCompleted ? .now : nil
                    } label: {
                        Label(session.isCompleted ? "Fait !" : "Marquer comme fait", systemImage: session.isCompleted ? "checkmark.circle.fill" : "circle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(session.isCompleted ? .statusDone : .glacierBlue)

                    Button {
                        onPostpone()
                    } label: {
                        Label("Reporter", systemImage: "calendar.badge.clock")
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .cardStyle()
    }
}

struct ExerciseRowView: View {
    let exercise: ExerciseEntry

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 1) {
                Text(exercise.name)
                    .font(.subheadline.weight(.medium))
                if !exercise.notes.isEmpty {
                    Text(exercise.notes)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                Text("\(exercise.sets) x \(exercise.reps)")
                    .font(.caption.monospacedDigit())
                Text(exercise.load)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
