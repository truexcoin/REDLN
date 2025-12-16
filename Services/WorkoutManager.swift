import Foundation
import SwiftData
import SwiftUI

@MainActor
@Observable
class WorkoutManager {
    static let shared = WorkoutManager()
    
    var activeSplit: WorkoutSplit?
    var activeSession: WorkoutSession?
    var exerciseSets: [String: [SetEntry]] = [:]
    var sortedExercises: [SplitExercise] = []
    
    var isWorkoutActive: Bool { activeSplit != nil }
    
    private init() {}
    
    func startWorkout(split: WorkoutSplit, exercises: [SplitExercise], context: ModelContext) {
        self.activeSplit = split
        self.sortedExercises = exercises.sorted { $0.orderIndex < $1.orderIndex }
        
        // Create session
        let session = WorkoutSession(splitId: split.id, splitName: split.name)
        context.insert(session)
        self.activeSession = session
        
        // Initialize sets tracking
        exerciseSets = [:]
        for ex in sortedExercises {
            exerciseSets[ex.exerciseId] = []
        }
    }
    
    func completeSet(exercise: SplitExercise, entry: SetEntry, context: ModelContext) {
        guard let session = activeSession else { return }
        
        let num = (exerciseSets[exercise.exerciseId]?.count ?? 0) + 1
        
        let completedSet = CompletedSet(
            exerciseId: exercise.exerciseId,
            exerciseName: exercise.name,
            setNumber: num,
            weight: entry.weight,
            reps: entry.reps
        )
        session.sets.append(completedSet)
        
        exerciseSets[exercise.exerciseId]?.append(entry)
        
        exercise.lastWeight = entry.weight
        exercise.lastReps = entry.reps
        exercise.lastUsedDate = Date()
        
        // Check for PRs
        _ = PRManager.shared.checkForPR(
            exerciseId: exercise.exerciseId,
            exerciseName: exercise.name,
            weight: entry.weight,
            reps: entry.reps,
            context: context
        )
        
        HapticManager.shared.setCompleted()
    }
    
    func finishWorkout(context: ModelContext) {
        activeSession?.complete()
        activeSplit?.lastUsed = Date()
        try? context.save()
        HapticManager.shared.workoutCompleted()
        
        // Clear state
        activeSplit = nil
        activeSession = nil
        exerciseSets = [:]
        sortedExercises = []
    }
    
    func cancelWorkout() {
        activeSplit = nil
        activeSession = nil
        exerciseSets = [:]
        sortedExercises = []
    }
    
    var totalSetsCompleted: Int {
        exerciseSets.values.reduce(0) { $0 + $1.count }
    }
}
