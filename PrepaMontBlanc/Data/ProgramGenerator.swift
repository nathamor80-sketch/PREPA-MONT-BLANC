import Foundation

/// Génère le calendrier complet du programme d'entraînement entre la date de début
/// et la date de l'ascension, quelle que soit la durée choisie (12 à 18 mois typiquement).
///
/// Découpage en 4 phases proportionnelles à la durée totale (Base 27% / Volume 33% /
/// Spécifique 33% / Affûtage 7%), avec une semaine de récupération (deload) toutes les
/// 4 semaines pour éviter le surentraînement sur un plan aussi long.
enum ProgramGenerator {
    static func generateSessions(startDate: Date, ascensionDate: Date) -> [WorkoutSession] {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: startDate)
        let end = calendar.startOfDay(for: ascensionDate)

        guard let totalDays = calendar.dateComponents([.day], from: start, to: end).day, totalDays > 7 else {
            return []
        }

        let baseEnd = Int(Double(totalDays) * 0.27)
        let volumeEnd = Int(Double(totalDays) * 0.60)
        let specifiqueEnd = Int(Double(totalDays) * 0.93)

        var sessions: [WorkoutSession] = []
        sessions.reserveCapacity(totalDays)

        for offset in 0..<totalDays {
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { continue }

            let phase: ProgramPhase
            switch offset {
            case ..<baseEnd: phase = .base
            case ..<volumeEnd: phase = .volume
            case ..<specifiqueEnd: phase = .specifique
            default: phase = .affutage
            }

            let weekIndex = offset / 7 + 1
            let isDeload = weekIndex % 4 == 0
            let dayType = dayType(forWeekday: calendar.component(.weekday, from: date))

            let content = sessionContent(for: dayType, phase: phase, isDeload: isDeload)

            sessions.append(
                WorkoutSession(
                    date: date,
                    dayType: dayType,
                    phase: phase,
                    weekIndex: weekIndex,
                    title: content.title,
                    sessionDescription: content.description,
                    exercises: content.exercises,
                    estimatedDurationMinutes: content.duration
                )
            )
        }

        return sessions
    }

    /// Lundi = bas du corps, Mardi = cardio, Mercredi = traction/dips, Jeudi = marche
    /// lestée, Vendredi = repos complet, Samedi = mobilité, Dimanche = sortie longue.
    private static func dayType(forWeekday weekday: Int) -> DayType {
        switch weekday {
        case 2: return .lowerBody
        case 3: return .cardio
        case 4: return .pullPush
        case 5: return .weightedHike
        case 6: return .rest
        case 7: return .mobility
        default: return .longOuting // 1 = dimanche
        }
    }

    private struct SessionContent {
        let title: String
        let description: String
        let exercises: [ExerciseEntry]
        let duration: Int
    }

    private static func sessionContent(for dayType: DayType, phase: ProgramPhase, isDeload: Bool) -> SessionContent {
        switch dayType {
        case .rest:
            return SessionContent(
                title: "Repos complet",
                description: "Jour de repos obligatoire. Récupération complète : pas d'entraînement, priorité au sommeil et à l'alimentation.",
                exercises: [],
                duration: 0
            )
        case .lowerBody:
            return lowerBody(phase: phase, isDeload: isDeload)
        case .pullPush:
            return pullPush(phase: phase, isDeload: isDeload)
        case .cardio:
            return cardio(phase: phase, isDeload: isDeload)
        case .weightedHike:
            return weightedHike(phase: phase, isDeload: isDeload)
        case .longOuting:
            return longOuting(phase: phase, isDeload: isDeload)
        case .mobility:
            return mobility(phase: phase)
        }
    }

    // MARK: - Bas du corps

    private static func lowerBody(phase: ProgramPhase, isDeload: Bool) -> SessionContent {
        var exercises: [ExerciseEntry]
        var duration: Int
        var desc: String

        switch phase {
        case .base:
            exercises = [
                .init(name: "Squat barre", sets: 3, reps: "10", load: "40 kg"),
                .init(name: "Fentes haltères", sets: 3, reps: "10 / jambe", load: "2 x 12 kg"),
                .init(name: "Soulevé de terre roumain", sets: 3, reps: "10", load: "40 kg"),
                .init(name: "Mollets debout haltères", sets: 3, reps: "15", load: "2 x 14 kg"),
                .init(name: "Gainage planche", sets: 3, reps: "40 s", load: "Poids du corps"),
            ]
            duration = 45
            desc = "Renforcement général du bas du corps, technique de squat et gainage de base."
        case .volume:
            exercises = [
                .init(name: "Squat barre", sets: 4, reps: "8", load: "55 kg"),
                .init(name: "Fentes bulgares haltères", sets: 3, reps: "10 / jambe", load: "2 x 16 kg"),
                .init(name: "Soulevé de terre roumain", sets: 4, reps: "8", load: "55 kg"),
                .init(name: "Mollets debout haltères", sets: 4, reps: "15", load: "2 x 16 kg"),
                .init(name: "Gainage planche lestée", sets: 3, reps: "45 s", load: "Gilet 8 kg"),
            ]
            duration = 55
            desc = "Montée en charge progressive : plus de volume et de charge sur les mouvements clés."
        case .specifique:
            exercises = [
                .init(name: "Squat barre", sets: 5, reps: "6", load: "65 kg"),
                .init(name: "Fentes marchées lestées", sets: 3, reps: "12 / jambe", load: "Gilet 10 kg"),
                .init(name: "Soulevé de terre roumain", sets: 4, reps: "8", load: "60 kg"),
                .init(name: "Mollets unilatéral", sets: 4, reps: "12 / jambe", load: "16 kg"),
                .init(name: "Gainage complexe (planche + rotations)", sets: 3, reps: "50 s", load: "Gilet 8 kg"),
            ]
            duration = 60
            desc = "Force spécifique portage : charge lourde et gainage lesté pour préparer le sac chargé."
        case .affutage:
            exercises = [
                .init(name: "Squat barre", sets: 3, reps: "5", load: "50 kg"),
                .init(name: "Fentes haltères", sets: 2, reps: "10 / jambe", load: "2 x 12 kg"),
                .init(name: "Soulevé de terre roumain", sets: 2, reps: "8", load: "45 kg"),
                .init(name: "Gainage planche", sets: 2, reps: "40 s", load: "Poids du corps"),
            ]
            duration = 35
            desc = "Affûtage : volume réduit, on maintient juste l'intensité et les sensations."
        }

        return applyDeload(title: "Bas du corps", description: desc, exercises: exercises, duration: duration, isDeload: isDeload)
    }

    // MARK: - Traction / Dips

    private static func pullPush(phase: ProgramPhase, isDeload: Bool) -> SessionContent {
        var exercises: [ExerciseEntry]
        var duration: Int
        var desc: String

        switch phase {
        case .base:
            exercises = [
                .init(name: "Tractions (assistées si besoin)", sets: 4, reps: "AMRAP", load: "Poids du corps"),
                .init(name: "Dips", sets: 4, reps: "AMRAP", load: "Poids du corps"),
                .init(name: "Rowing haltère 1 bras", sets: 3, reps: "10 / bras", load: "16 kg"),
                .init(name: "Développé militaire haltères", sets: 3, reps: "10", load: "2 x 10 kg"),
                .init(name: "Gainage latéral", sets: 2, reps: "30 s / côté", load: "Poids du corps"),
            ]
            duration = 40
            desc = "Construction de la force de traction et du haut du corps."
        case .volume:
            exercises = [
                .init(name: "Tractions lestées", sets: 5, reps: "6", load: "+5 kg"),
                .init(name: "Dips lestés", sets: 5, reps: "8", load: "+5 kg"),
                .init(name: "Rowing haltère 1 bras", sets: 4, reps: "10 / bras", load: "18 kg"),
                .init(name: "Développé militaire haltères", sets: 4, reps: "8", load: "2 x 12 kg"),
                .init(name: "Gainage latéral", sets: 3, reps: "40 s / côté", load: "Poids du corps"),
            ]
            duration = 50
            desc = "Ajout de lest sur tractions et dips pour continuer à progresser en force."
        case .specifique:
            exercises = [
                .init(name: "Tractions lestées", sets: 5, reps: "6", load: "+8 kg"),
                .init(name: "Dips lestés", sets: 5, reps: "8", load: "+8 kg"),
                .init(name: "Rowing / tirage horizontal", sets: 4, reps: "8", load: "20 kg"),
                .init(name: "Développé militaire haltères", sets: 4, reps: "8", load: "2 x 14 kg"),
                .init(name: "Suspension à la barre (dead hang)", sets: 3, reps: "max", load: "Poids du corps"),
            ]
            duration = 55
            desc = "Force maximale haut du corps, utile pour le passage de mains courantes et via ferrata."
        case .affutage:
            exercises = [
                .init(name: "Tractions", sets: 3, reps: "6", load: "Poids du corps"),
                .init(name: "Dips", sets: 3, reps: "8", load: "Poids du corps"),
                .init(name: "Rowing haltère 1 bras", sets: 2, reps: "10 / bras", load: "14 kg"),
                .init(name: "Gainage latéral", sets: 2, reps: "30 s / côté", load: "Poids du corps"),
            ]
            duration = 30
            desc = "Affûtage : on décharge le volume, on garde le geste."
        }

        return applyDeload(title: "Traction / Dips", description: desc, exercises: exercises, duration: duration, isDeload: isDeload)
    }

    // MARK: - Cardio

    private static func cardio(phase: ProgramPhase, isDeload: Bool) -> SessionContent {
        var exercises: [ExerciseEntry]
        var duration: Int
        var desc: String

        switch phase {
        case .base:
            exercises = [.init(name: "Course à pied ou vélo, allure facile continue", sets: 1, reps: "30-35 min", load: "Zone 2 (aisance respiratoire)")]
            duration = 35
            desc = "Cardio fondamental à faible intensité pour construire la base aérobie."
        case .volume:
            exercises = [.init(name: "Fractionné modéré : 6 x 3 min rapide / 2 min récup", sets: 6, reps: "3 min", load: "Zone 3-4")]
            duration = 45
            desc = "Introduction d'intensité pour développer la capacité aérobie."
        case .specifique:
            exercises = [.init(name: "Course à pied ou vélo soutenu", sets: 1, reps: "60 min", load: "Zone 2-3 continue")]
            duration = 60
            desc = "Endurance spécifique longue durée, proche de l'effort d'ascension."
        case .affutage:
            exercises = [.init(name: "Course à pied légère", sets: 1, reps: "25 min", load: "Zone 2, décontracté")]
            duration = 25
            desc = "Cardio léger d'entretien avant l'objectif."
        }

        return applyDeload(title: "Cardio", description: desc, exercises: exercises, duration: duration, isDeload: isDeload)
    }

    // MARK: - Marche lestée / dénivelé simulé

    private static func weightedHike(phase: ProgramPhase, isDeload: Bool) -> SessionContent {
        var exercises: [ExerciseEntry]
        var duration: Int
        var desc: String

        switch phase {
        case .base:
            exercises = [.init(name: "Marche rapide", sets: 1, reps: "40 min", load: "Gilet 6 kg")]
            duration = 40
            desc = "Habituer le corps au port de charge sur marche plate."
        case .volume:
            exercises = [.init(name: "Marche + escaliers / tapis incliné 15%", sets: 1, reps: "60 min", load: "Gilet 10 kg")]
            duration = 60
            desc = "Simulation de dénivelé : escaliers ou tapis incliné, gilet lesté renforcé."
        case .specifique:
            exercises = [.init(name: "Marche longue + dénivelé simulé (escaliers / tapis incliné 20%)", sets: 1, reps: "90 min", load: "Gilet 14 kg + sac")]
            duration = 90
            desc = "Volume et charge proches des conditions réelles d'ascension."
        case .affutage:
            exercises = [.init(name: "Marche légère", sets: 1, reps: "30 min", load: "Gilet 6 kg")]
            duration = 30
            desc = "Entretien léger, on lève le pied sur la charge."
        }

        return applyDeload(title: "Marche lestée", description: desc, exercises: exercises, duration: duration, isDeload: isDeload)
    }

    // MARK: - Sortie longue du weekend

    private static func longOuting(phase: ProgramPhase, isDeload: Bool) -> SessionContent {
        var exercises: [ExerciseEntry]
        var duration: Int
        var desc: String

        switch phase {
        case .base:
            exercises = [.init(name: "Randonnée ou sortie longue vélo / course", sets: 1, reps: "1h30", load: "Sac léger")]
            duration = 90
            desc = "Sortie longue à intensité modérée pour construire l'endurance de fond."
        case .volume:
            exercises = [.init(name: "Sortie longue sac chargé (dénivelé si possible, sinon escaliers)", sets: 1, reps: "2h30-3h", load: "Sac 10-12 kg")]
            duration = 180
            desc = "Sortie longue avec charge, cœur du bloc Volume."
        case .specifique:
            exercises = [.init(name: "Sortie très longue sac chargé (type Gran Paradiso / Breithorn)", sets: 1, reps: "5-7h", load: "Sac 12-15 kg")]
            duration = 360
            desc = "Sortie test grandeur nature : durée et charge proches d'une vraie course en altitude."
        case .affutage:
            exercises = [.init(name: "Sortie longue allégée", sets: 1, reps: "2h", load: "Sac léger 5 kg")]
            duration = 120
            desc = "On raccourcit et on allège pour arriver frais le jour J."
        }

        return applyDeload(title: "Sortie longue", description: desc, exercises: exercises, duration: duration, isDeload: isDeload)
    }

    // MARK: - Mobilité / récupération active

    private static func mobility(phase: ProgramPhase) -> SessionContent {
        let exercises: [ExerciseEntry] = [
            .init(name: "Étirements complets", sets: 1, reps: "15 min", load: "Poids du corps"),
            .init(name: "Mobilité hanches / chevilles", sets: 1, reps: "15 min", load: "Poids du corps"),
            .init(name: "Auto-massage (rouleau ou balle)", sets: 1, reps: "10 min", load: "-"),
        ]
        return SessionContent(
            title: "Mobilité",
            description: "Journée de récupération active : mobilité et relâchement musculaire, sans charger l'organisme.",
            exercises: exercises,
            duration: 40
        )
    }

    // MARK: - Deload

    /// Semaine de récupération toutes les 4 semaines : volume réduit d'environ 30%.
    private static func applyDeload(title: String, description: String, exercises: [ExerciseEntry], duration: Int, isDeload: Bool) -> SessionContent {
        guard isDeload else {
            return SessionContent(title: title, description: description, exercises: exercises, duration: duration)
        }

        let reduced = exercises.map { exercise -> ExerciseEntry in
            var copy = exercise
            copy.sets = max(2, Int((Double(exercise.sets) * 0.7).rounded()))
            return copy
        }

        return SessionContent(
            title: title,
            description: description + " (Semaine de récupération : volume réduit d'environ 30%.)",
            exercises: reduced,
            duration: Int(Double(duration) * 0.7)
        )
    }
}
