import Foundation
import SwiftData

/// Types of personal records tracked
enum PRType: String, Codable, CaseIterable {
    case maxWeight = "maxWeight"    // Heaviest weight lifted for any reps
    case maxReps = "maxReps"        // Most reps at any weight
    case maxVolume = "maxVolume"    // Highest (weight × reps) in a single set
    
    var displayName: String {
        switch self {
        case .maxWeight: return "Max Weight"
        case .maxReps: return "Max Reps"
        case .maxVolume: return "Max Volume"
        }
    }
    
    var icon: String {
        switch self {
        case .maxWeight: return "scalemass.fill"
        case .maxReps: return "repeat.circle.fill"
        case .maxVolume: return "chart.bar.fill"
        }
    }
    
    var emoji: String {
        switch self {
        case .maxWeight: return "🏋️"
        case .maxReps: return "🔁"
        case .maxVolume: return "📊"
        }
    }
}

@Model
final class PersonalRecord {
    var id: UUID
    var exerciseId: String
    var exerciseName: String
    var type: PRType
    var value: Double
    var date: Date
    var previousValue: Double?  // For showing improvement
    
    init(exerciseId: String, exerciseName: String, type: PRType, value: Double, previousValue: Double? = nil) {
        self.id = UUID()
        self.exerciseId = exerciseId
        self.exerciseName = exerciseName
        self.type = type
        self.value = value
        self.date = Date()
        self.previousValue = previousValue
    }
    
    /// Formatted display of the PR value
    var displayValue: String {
        switch type {
        case .maxWeight:
            return "\(Int(value)) lbs"
        case .maxReps:
            return "\(Int(value)) reps"
        case .maxVolume:
            return "\(Int(value)) lbs vol"
        }
    }
    
    /// Improvement over previous record
    var improvement: Double? {
        guard let prev = previousValue, prev > 0 else { return nil }
        return value - prev
    }
    
    /// Formatted improvement string
    var improvementDisplay: String? {
        guard let imp = improvement else { return nil }
        let sign = imp > 0 ? "+" : ""
        switch type {
        case .maxWeight, .maxVolume:
            return "\(sign)\(Int(imp)) lbs"
        case .maxReps:
            return "\(sign)\(Int(imp)) reps"
        }
    }
}
