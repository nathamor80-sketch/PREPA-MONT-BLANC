import Foundation

/// Modèle d'une quête du mois : le contenu change chaque mois, la valeur cible
/// est recalculée pour tenir compte du nombre de jours réels du mois.
struct MonthlyQuestTemplate {
    let title: String
    let details: String
    let unit: String
    /// Cible pour un mois de 30 jours ; mise à l'échelle selon le nombre de jours réel.
    let baseTarget30d: Double
}

enum MonthlyQuestBank {
    /// 6 thèmes qui tournent en fonction du numéro du mois écoulé depuis le début du programme.
    static let templates: [MonthlyQuestTemplate] = [
        MonthlyQuestTemplate(
            title: "Dénivelé cumulé du mois",
            details: "Grimpe l'équivalent du dénivelé du Mont Blanc (4810 m) en cumulé ce mois-ci, via escaliers, tapis incliné ou sorties.",
            unit: "m D+",
            baseTarget30d: 4810
        ),
        MonthlyQuestTemplate(
            title: "Distance cumulée",
            details: "Cumule un maximum de kilomètres en course à pied et marche ce mois-ci.",
            unit: "km",
            baseTarget30d: 120
        ),
        MonthlyQuestTemplate(
            title: "Minutes de gainage cumulées",
            details: "Cumule des minutes de gainage (planche, gainage latéral...) tout au long du mois.",
            unit: "min",
            baseTarget30d: 90
        ),
        MonthlyQuestTemplate(
            title: "Tractions cumulées",
            details: "Cumule un maximum de tractions sur le mois complet.",
            unit: "tractions",
            baseTarget30d: 400
        ),
        MonthlyQuestTemplate(
            title: "Heures sac lesté",
            details: "Cumule des heures de marche ou randonnée avec gilet lesté ou sac chargé.",
            unit: "h",
            baseTarget30d: 12
        ),
        MonthlyQuestTemplate(
            title: "Nuits à 8h de sommeil",
            details: "Vise un maximum de nuits complètes à 8h de sommeil ce mois-ci, pilier de la récupération.",
            unit: "nuits",
            baseTarget30d: 20
        ),
    ]

    static func template(forMonthIndex monthIndex: Int) -> MonthlyQuestTemplate {
        templates[monthIndex % templates.count]
    }
}
