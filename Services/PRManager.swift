import Foundation
import SwiftData

@MainActor
@Observable
class PRManager {
    static let shared = PRManager()
    
    /// Recently detected PRs (for celebration UI)
    var recentlyDetectedPRs: [PersonalRecord] = []
    
    /// Show celebration flag
    var showCelebration: Bool = false
    
    private init() {}
    
    /// Check for new PRs when completing a set
    /// Returns any new PRs that were achieved
    func checkForPR(
        exerciseId: String,
        exerciseName: String,
        weight: Double,
        reps: Int,
        context: ModelContext
    ) -> [PersonalRecord] {
        var newPRs: [PersonalRecord] = []
        let volume = weight * Double(reps)
        
        // Fetch existing PRs for this exercise
        let descriptor = FetchDescriptor<PersonalRecord>(
            predicate: #Predicate { $0.exerciseId == exerciseId }
        )
        let existingPRs = (try? context.fetch(descriptor)) ?? []
        
        // Check Max Weight PR
        let existingMaxWeight = existingPRs.first { $0.type == .maxWeight }
        if weight > (existingMaxWeight?.value ?? 0) {
            let pr = PersonalRecord(
                exerciseId: exerciseId,
                exerciseName: exerciseName,
                type: .maxWeight,
                value: weight,
                previousValue: existingMaxWeight?.value
            )
            // Delete old PR if exists
            if let old = existingMaxWeight { context.delete(old) }
            context.insert(pr)
            newPRs.append(pr)
        }
        
        // Check Max Reps PR
        let existingMaxReps = existingPRs.first { $0.type == .maxReps }
        if Double(reps) > (existingMaxReps?.value ?? 0) {
            let pr = PersonalRecord(
                exerciseId: exerciseId,
                exerciseName: exerciseName,
                type: .maxReps,
                value: Double(reps),
                previousValue: existingMaxReps?.value
            )
            if let old = existingMaxReps { context.delete(old) }
            context.insert(pr)
            newPRs.append(pr)
        }
        
        // Check Max Volume PR
        let existingMaxVolume = existingPRs.first { $0.type == .maxVolume }
        if volume > (existingMaxVolume?.value ?? 0) {
            let pr = PersonalRecord(
                exerciseId: exerciseId,
                exerciseName: exerciseName,
                type: .maxVolume,
                value: volume,
                previousValue: existingMaxVolume?.value
            )
            if let old = existingMaxVolume { context.delete(old) }
            context.insert(pr)
            newPRs.append(pr)
        }
        
        // Update celebration state
        if !newPRs.isEmpty {
            recentlyDetectedPRs = newPRs
            showCelebration = true
            HapticManager.shared.prAchieved()
        }
        
        return newPRs
    }
    
    /// Clear celebration state
    func dismissCelebration() {
        showCelebration = false
        recentlyDetectedPRs = []
    }
    
    /// Get PRs from the last N days
    func getRecentPRs(days: Int, context: ModelContext) -> [PersonalRecord] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let descriptor = FetchDescriptor<PersonalRecord>(
            predicate: #Predicate { $0.date >= cutoff },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }
    
    /// Get all-time PRs grouped by exercise
    func getAllTimePRs(context: ModelContext) -> [String: [PersonalRecord]] {
        let descriptor = FetchDescriptor<PersonalRecord>(
            sortBy: [SortDescriptor(\.exerciseName), SortDescriptor(\.type.rawValue)]
        )
        let allPRs = (try? context.fetch(descriptor)) ?? []
        return Dictionary(grouping: allPRs) { $0.exerciseName }
    }
}
