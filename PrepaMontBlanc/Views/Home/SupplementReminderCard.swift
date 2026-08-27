import SwiftUI

struct SupplementReminderCard: View {
    let logs: [SupplementLog]
    var onToggle: (SupplementType) -> Void

    private func log(for type: SupplementType) -> SupplementLog? {
        logs.first { $0.type == type }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Compléments du jour", systemImage: "pills.fill")
                .font(.headline)

            ForEach(SupplementType.allCases) { type in
                let isTaken = log(for: type)?.isTaken ?? false
                Button {
                    onToggle(type)
                } label: {
                    HStack {
                        Image(systemName: type.icon)
                            .foregroundStyle(Color.glacierBlue)
                            .frame(width: 22)
                        Text(type.displayName)
                            .foregroundStyle(.primary)
                        Spacer()
                        Image(systemName: isTaken ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(isTaken ? Color.statusDone : Color.secondary)
                    }
                }
                .buttonStyle(.plain)

                if type != SupplementType.allCases.last {
                    Divider()
                }
            }
        }
        .cardStyle()
    }
}
