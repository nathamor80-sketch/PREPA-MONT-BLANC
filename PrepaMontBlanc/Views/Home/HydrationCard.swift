import SwiftUI

struct HydrationCard: View {
    let currentML: Int
    let goalML: Int
    var onAdd: (Int) -> Void

    private var ratio: Double {
        guard goalML > 0 else { return 0 }
        return min(Double(currentML) / Double(goalML), 1.0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Hydratation", systemImage: "drop.fill")
                    .font(.headline)
                    .foregroundStyle(Color.glacierBlue)
                Spacer()
                Text("\(currentML) / \(goalML) ml")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.stoneGrayLight)
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.glacierBlue.gradient)
                        .frame(width: geo.size.width * ratio)
                }
            }
            .frame(height: 18)

            HStack(spacing: 10) {
                ForEach([250, 500, 1000], id: \.self) { amount in
                    Button("+\(amount == 1000 ? "1L" : "\(amount)ml")") {
                        onAdd(amount)
                    }
                    .buttonStyle(.bordered)
                    .tint(.glacierBlue)
                }
            }
        }
        .cardStyle()
    }
}
