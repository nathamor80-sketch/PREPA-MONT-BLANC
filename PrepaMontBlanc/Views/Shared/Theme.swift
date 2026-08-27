import SwiftUI

/// Palette "montagne" : bleu glacier / blanc / gris pierre, avec deux accents
/// (orange sommet, vert mousse) pour la lisibilité du code couleur.
extension Color {
    static let glacierBlue = Color(red: 0.16, green: 0.42, blue: 0.62)
    static let glacierBlueLight = Color(red: 0.55, green: 0.75, blue: 0.88)
    static let stoneGray = Color(red: 0.42, green: 0.45, blue: 0.49)
    static let stoneGrayLight = Color(red: 0.88, green: 0.89, blue: 0.91)
    static let summitOrange = Color(red: 0.88, green: 0.53, blue: 0.20)
    static let mossGreen = Color(red: 0.35, green: 0.55, blue: 0.40)
    static let snowWhite = Color(red: 0.98, green: 0.98, blue: 0.99)

    static let statusDone = Color(red: 0.35, green: 0.60, blue: 0.42)
    static let statusMissed = Color(red: 0.75, green: 0.30, blue: 0.28)
}

struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 3)
            )
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardBackground())
    }
}
