import SwiftUI

/// Type de séance dans le programme d'entraînement.
enum DayType: String, Codable, CaseIterable {
    case lowerBody      // Muscu bas du corps
    case pullPush       // Traction / dips / haut du corps
    case cardio         // Course à pied / vélo
    case weightedHike   // Marche gilet lesté / dénivelé simulé
    case longOuting     // Sortie longue du weekend
    case mobility       // Mobilité / récupération active
    case rest           // Repos complet obligatoire

    var displayName: String {
        switch self {
        case .lowerBody: return "Bas du corps"
        case .pullPush: return "Traction / Dips"
        case .cardio: return "Cardio"
        case .weightedHike: return "Marche lestée"
        case .longOuting: return "Sortie longue"
        case .mobility: return "Mobilité"
        case .rest: return "Repos"
        }
    }

    var icon: String {
        switch self {
        case .lowerBody: return "figure.strengthtraining.traditional"
        case .pullPush: return "figure.climbing"
        case .cardio: return "figure.run"
        case .weightedHike: return "figure.hiking"
        case .longOuting: return "mountain.2.fill"
        case .mobility: return "figure.cooldown"
        case .rest: return "bed.double.fill"
        }
    }

    var color: Color {
        switch self {
        case .lowerBody: return .stoneGray
        case .pullPush: return .stoneGray
        case .cardio: return .glacierBlue
        case .weightedHike: return .glacierBlue
        case .longOuting: return .summitOrange
        case .mobility: return .mossGreen
        case .rest: return .secondary
        }
    }
}

/// Les quatre phases du programme périodisé.
enum ProgramPhase: String, Codable, CaseIterable {
    case base = "Base"
    case volume = "Volume"
    case specifique = "Spécifique"
    case affutage = "Affûtage"

    var phaseDescription: String {
        switch self {
        case .base:
            return "Renforcement général, cardio fondamental et technique."
        case .volume:
            return "Montée en charge, sorties longues, gilet lesté, simulation de dénivelé."
        case .specifique:
            return "Sorties très longues sac chargé, altitude simulée, tests type Gran Paradiso / Breithorn."
        case .affutage:
            return "Réduction du volume, maintien de l'intensité avant l'ascension."
        }
    }
}

enum SupplementType: String, Codable, CaseIterable, Identifiable {
    case creatine
    case magnesium
    case omega3
    case electrolytes

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .creatine: return "Créatine"
        case .magnesium: return "Magnésium"
        case .omega3: return "Oméga-3"
        case .electrolytes: return "Électrolytes"
        }
    }

    var icon: String {
        switch self {
        case .creatine: return "bolt.fill"
        case .magnesium: return "moon.fill"
        case .omega3: return "drop.fill"
        case .electrolytes: return "sparkles"
        }
    }

    /// Heure par défaut (minutes depuis minuit) pour le rappel.
    var defaultReminderMinutes: Int {
        switch self {
        case .creatine: return 8 * 60
        case .magnesium: return 22 * 60
        case .omega3: return 12 * 60 + 30
        case .electrolytes: return 17 * 60
        }
    }

    var note: String {
        switch self {
        case .creatine: return "Tous les jours"
        case .magnesium: return "Le soir"
        case .omega3: return "Au repas"
        case .electrolytes: return "Jours d'effort > 1h30"
        }
    }

    /// Si vrai, un rappel automatique est planifié seulement quand la séance du jour le justifie.
    var isConditional: Bool { self == .electrolytes }
}

enum QuestCategory: String, Codable, CaseIterable {
    case endurance
    case force
    case recuperation
    case nutrition
    case mobilite

    var displayName: String {
        switch self {
        case .endurance: return "Endurance"
        case .force: return "Force"
        case .recuperation: return "Récupération"
        case .nutrition: return "Nutrition"
        case .mobilite: return "Mobilité"
        }
    }

    var icon: String {
        switch self {
        case .endurance: return "figure.run.circle.fill"
        case .force: return "dumbbell.fill"
        case .recuperation: return "bed.double.circle.fill"
        case .nutrition: return "leaf.fill"
        case .mobilite: return "figure.flexibility"
        }
    }
}
