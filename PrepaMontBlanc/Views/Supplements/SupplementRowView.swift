import SwiftUI

struct SupplementRowView: View {
    let type: SupplementType
    let isTaken: Bool
    let streak: Int
    let reminderMinutes: Int
    var onToggle: () -> Void
    var onTimeChange: (Int) -> Void

    private var timeBinding: Binding<Date> {
        Binding(
            get: {
                var components = DateComponents()
                components.hour = reminderMinutes / 60
                components.minute = reminderMinutes % 60
                return Calendar.current.date(from: components) ?? .now
            },
            set: { newDate in
                let components = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                let minutes = (components.hour ?? 0) * 60 + (components.minute ?? 0)
                onTimeChange(minutes)
            }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: type.icon)
                    .font(.title3)
                    .foregroundStyle(Color.glacierBlue)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 1) {
                    Text(type.displayName).font(.headline)
                    Text(type.note).font(.caption).foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    onToggle()
                } label: {
                    Image(systemName: isTaken ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundStyle(isTaken ? Color.statusDone : Color.secondary)
                }
                .buttonStyle(.plain)
            }

            HStack {
                Label("\(streak) j. de suite", systemImage: "flame.fill")
                    .font(.caption)
                    .foregroundStyle(Color.summitOrange)

                Spacer()

                if !type.isConditional {
                    DatePicker("Heure", selection: timeBinding, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .scaleEffect(0.9)
                }
            }
        }
        .cardStyle()
    }
}
