import Foundation

/// Banque statique de quêtes bonus facultatives. Une quête est tirée au sort chaque
/// jour (sauf repos complet) dans HomeView / QuestManager.
enum QuestBank {
    static let all: [Quest] = [
        Quest(id: "pushups_50", title: "50 pompes réparties", details: "Fais 50 pompes au total, réparties comme tu veux dans la journée.", category: .force),
        Quest(id: "steps_5000", title: "5000 pas supplémentaires", details: "Ajoute 5000 pas à ton total habituel du jour.", category: .endurance),
        Quest(id: "plank_3min", title: "3 min de gainage cumulé", details: "Cumule 3 minutes de planche (plusieurs séries autorisées).", category: .force),
        Quest(id: "stairs_10x", title: "10 montées d'escalier sans pause", details: "Monte un escalier 10 fois d'affilée, sans t'arrêter en cours de série.", category: .endurance),
        Quest(id: "stretch_10min", title: "10 min d'étirements avant de dormir", details: "Termine ta journée par 10 minutes d'étirements complets.", category: .recuperation),
        Quest(id: "no_added_sugar", title: "Zéro sucre ajouté", details: "Aucune sucrerie ni sucre ajouté aujourd'hui.", category: .nutrition),
        Quest(id: "sleep_8h", title: "8h de sommeil", details: "Vise une nuit de 8 heures de sommeil.", category: .recuperation),
        Quest(id: "squats_20_wake", title: "20 squats au réveil", details: "Fais 20 squats dans les 15 minutes après le réveil.", category: .force),
        Quest(id: "walk_after_lunch", title: "15 min de marche après le déjeuner", details: "Marche 15 minutes juste après le repas de midi.", category: .mobilite),
        Quest(id: "hydration_before_noon", title: "1L d'eau avant midi", details: "Bois au moins 1 litre d'eau avant midi.", category: .nutrition),
        Quest(id: "mobility_hips_10min", title: "10 min de mobilité hanches/chevilles", details: "Travaille la mobilité des hanches et des chevilles, essentielle en montagne.", category: .mobilite),
        Quest(id: "cold_shower", title: "Douche froide 30 sec", details: "Termine ta douche par 30 secondes d'eau froide pour la récupération.", category: .recuperation),
        Quest(id: "screen_off_1h", title: "Écrans coupés 1h avant le coucher", details: "Pas d'écran dans l'heure qui précède le coucher.", category: .recuperation),
        Quest(id: "dips_30", title: "30 dips répartis", details: "Fais 30 dips au total dans la journée, en plusieurs séries si besoin.", category: .force),
        Quest(id: "pullups_20", title: "20 tractions réparties", details: "Cumule 20 tractions (assistées si besoin) dans la journée.", category: .force),
        Quest(id: "core_circuit", title: "Circuit gainage complet", details: "Enchaîne planche, gainage latéral (x2) et superman, 45 sec chacun.", category: .force),
        Quest(id: "balance_5min", title: "5 min d'équilibre sur un pied", details: "Cumule 5 minutes d'exercices d'équilibre, utile pour les terrains instables.", category: .mobilite),
        Quest(id: "extra_bike_20min", title: "20 min de vélo bonus", details: "Ajoute 20 minutes de vélo en plus du programme du jour.", category: .endurance),
        Quest(id: "protein_each_meal", title: "Protéines à chaque repas", details: "Inclus une source de protéines à chaque repas de la journée.", category: .nutrition),
        Quest(id: "foam_rolling", title: "10 min d'auto-massage", details: "Utilise un rouleau de massage ou une balle 10 minutes sur les jambes.", category: .recuperation),
        Quest(id: "backpack_carry", title: "30 min avec le sac chargé à la maison", details: "Porte ton sac à dos chargé 30 minutes en faisant tes tâches quotidiennes.", category: .endurance),
        Quest(id: "no_elevator", title: "Zéro ascenseur aujourd'hui", details: "Prends uniquement les escaliers toute la journée.", category: .endurance),
        Quest(id: "breathing_exercise", title: "10 min de respiration contrôlée", details: "Pratique 10 minutes de respiration lente et profonde (utile en altitude).", category: .recuperation),
        Quest(id: "lunges_40", title: "40 fentes réparties", details: "Cumule 40 fentes (20 par jambe) dans la journée.", category: .force),
        Quest(id: "meal_prep", title: "Prépare un repas équilibré maison", details: "Cuisine un repas complet fait maison, riche en légumes et protéines.", category: .nutrition),
        Quest(id: "wall_sit_5min", title: "5 min de chaise contre le mur cumulées", details: "Cumule 5 minutes de gainage isométrique des cuisses (wall sit).", category: .force),
        Quest(id: "early_morning_walk", title: "Marche à jeun 20 min", details: "Fais une marche de 20 minutes avant le petit-déjeuner.", category: .endurance),
        Quest(id: "journal_training", title: "Note tes sensations du jour", details: "Écris 3 lignes sur ton état de forme, fatigue et motivation.", category: .recuperation),
        Quest(id: "grip_strength", title: "3 x 1 min de suspension à la barre", details: "Cumule 3 minutes suspendu à la barre de traction (dead hang), en plusieurs fois.", category: .force),
        Quest(id: "electrolytes_check", title: "Anticipe tes électrolytes", details: "Prépare ta gourde avec électrolytes avant même de sortir t'entraîner.", category: .nutrition),
    ]

    static func quest(id: String) -> Quest? {
        all.first { $0.id == id }
    }

    /// Tire une quête de façon stable pour une date donnée (même quête toute la journée,
    /// change automatiquement le lendemain).
    static func questForDate(_ date: Date) -> Quest {
        let calendar = Calendar.current
        let dayNumber = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        let index = dayNumber % all.count
        return all[index]
    }
}
