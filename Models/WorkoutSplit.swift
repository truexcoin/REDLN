import Foundation
import SwiftData

@Model
final class WorkoutSplit {
    var id: UUID
    var name: String
    var createdAt: Date
    var lastUsed: Date?
    
    // Performance: Use native SwifData relationship with Cascade delete
    // SwiftData automatically lazily loads this, but since we access it immediately in ActiveWorkoutView,
    // it's efficient native lazy loading (faulting) rather than JSON decoding.
    @Relationship(deleteRule: .cascade, inverse: \SplitExercise.split)
    var exercises: [SplitExercise] = []
    
    init(name: String) {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
        self.exercises = []
    }
}
