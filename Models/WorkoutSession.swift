import Foundation
import SwiftData

@Model
final class WorkoutSession {
    var id: UUID
    var splitId: UUID?
    var splitName: String
    var startedAt: Date
    var completedAt: Date?
    var sets: [CompletedSet]
    var notes: String?
    
    init(splitId: UUID? = nil, splitName: String = "Quick Workout") {
        self.id = UUID()
        self.splitId = splitId
        self.splitName = splitName
        self.startedAt = Date()
        self.sets = []
    }
    
    var totalVolume: Double { sets.reduce(0) { $0 + ($1.weight * Double($1.reps)) } }
    var totalSets: Int { sets.count }
    var durationMinutes: Int? {
        guard let completed = completedAt else { return nil }
        return Int(completed.timeIntervalSince(startedAt) / 60)
    }
    
    func complete() { completedAt = Date() }
}

@Model
final class CompletedSet {
    var id: UUID
    var exerciseId: String
    var exerciseName: String  // Store name directly
    var setNumber: Int
    var weight: Double
    var reps: Int
    var completedAt: Date
    var rpe: Int?
    
    init(exerciseId: String, exerciseName: String = "", setNumber: Int, weight: Double, reps: Int) {
        self.id = UUID()
        self.exerciseId = exerciseId
        self.exerciseName = exerciseName.isEmpty ? exerciseId.replacingOccurrences(of: "_", with: " ").capitalized : exerciseName
        self.setNumber = setNumber
        self.weight = weight
        self.reps = reps
        self.completedAt = Date()
    }
    
    var volume: Double { weight * Double(reps) }
}
