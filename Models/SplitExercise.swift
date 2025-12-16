import Foundation
import SwiftData

@Model
final class SplitExercise {
    var id: UUID
    var exerciseId: String
    var orderIndex: Int
    var name: String
    var primaryMuscle: String
    var equipment: String
    var lastWeight: Double?
    var lastReps: Int?
    var lastUsedDate: Date?
    
    // Goal for this exercise (user-defined)
    var goalSets: Int?
    var goalReps: Int?
    
    // Explicit ID for robust fetching (bypassing relationship faults)
    var splitId: UUID
    
    // Relationship back to parent split
    var split: WorkoutSplit?
    
    init(exerciseId: String, orderIndex: Int, name: String, muscle: String = "", equipment: String = "", splitId: UUID, goalSets: Int? = nil, goalReps: Int? = nil) {
        self.id = UUID()
        self.exerciseId = exerciseId
        self.orderIndex = orderIndex
        self.name = name
        self.primaryMuscle = muscle
        self.equipment = equipment
        self.splitId = splitId
        self.goalSets = goalSets
        self.goalReps = goalReps
    }
}
