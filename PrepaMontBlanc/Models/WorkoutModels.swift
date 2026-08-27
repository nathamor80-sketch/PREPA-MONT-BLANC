import Foundation
import SwiftData

/// Un exercice au sein d'une séance. Stocké en tant que valeur (Codable) directement
/// sur la séance : pas besoin d'une relation SwiftData séparée pour une simple liste.
struct ExerciseEntry: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var sets: Int
    var reps: String   // "12", "AMRAP", "30 min"...
    var load: String   // "Poids du corps", "20 kg", "Gilet 12 kg"...
    var notes: String = ""
}

@Model
final class WorkoutSession {
    @Attribute(.unique) var id: UUID
    var date: Date
    var dayTypeRaw: String
    var phaseRaw: String
    var weekIndex: Int
    var title: String
    var sessionDescription: String
    var exercises: [ExerciseEntry]
    var estimatedDurationMinutes: Int
    var isCompleted: Bool
    var completedDate: Date?
    var isPostponed: Bool

    var dayType: DayType {
        get { DayType(rawValue: dayTypeRaw) ?? .rest }
        set { dayTypeRaw = newValue.rawValue }
    }

    var phase: ProgramPhase {
        get { ProgramPhase(rawValue: phaseRaw) ?? .base }
        set { phaseRaw = newValue.rawValue }
    }

    var isRestDay: Bool { dayType == .rest }

    init(
        id: UUID = UUID(),
        date: Date,
        dayType: DayType,
        phase: ProgramPhase,
        weekIndex: Int,
        title: String,
        sessionDescription: String,
        exercises: [ExerciseEntry],
        estimatedDurationMinutes: Int,
        isCompleted: Bool = false,
        completedDate: Date? = nil,
        isPostponed: Bool = false
    ) {
        self.id = id
        self.date = date
        self.dayTypeRaw = dayType.rawValue
        self.phaseRaw = phase.rawValue
        self.weekIndex = weekIndex
        self.title = title
        self.sessionDescription = sessionDescription
        self.exercises = exercises
        self.estimatedDurationMinutes = estimatedDurationMinutes
        self.isCompleted = isCompleted
        self.completedDate = completedDate
        self.isPostponed = isPostponed
    }
}
