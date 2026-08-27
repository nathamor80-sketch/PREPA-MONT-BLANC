import SwiftUI

struct CountdownCard: View {
    let daysRemaining: Int
    let ascensionDate: Date

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: ascensionDate)
    }

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "mountain.2.fill")
                .font(.system(size: 34))
                .foregroundStyle(Color.glacierBlue)

            VStack(alignment: .leading, spacing: 2) {
                Text(daysRemaining >= 0 ? "J-\(daysRemaining) avant le sommet" : "Objectif dépassé")
                    .font(.title3.bold())
                Text("Ascension prévue le \(dateLabel)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .cardStyle()
    }
}

#Preview {
    CountdownCard(daysRemaining: 214, ascensionDate: .now)
        .padding()
}
