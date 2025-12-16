import Foundation

/// Represents an exercise from the exercise database
struct Exercise: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let force: String?
    let level: String
    let mechanic: String?
    let equipment: String?
    let primaryMuscles: [String]
    let secondaryMuscles: [String]
    let instructions: [String]
    let category: String
    let images: [String]
    
    /// Common gym names/aliases for this exercise
    var aliases: [String]?
    
    var thumbnailImage: String? { images.first }
    var primaryMuscle: String? { primaryMuscles.first }
    
    var searchableText: String {
        let aliasText = aliases?.joined(separator: " ") ?? ""
        let muscleText = primaryMuscles.joined(separator: " ")
        return "\(name) \(aliasText) \(muscleText) \(equipment ?? "")".lowercased()
    }
}

enum MuscleGroup: String, CaseIterable {
    case chest, back = "lats", shoulders, biceps, triceps, forearms
    case abdominals, quadriceps, hamstrings, glutes, calves, traps
    var displayName: String { rawValue.capitalized }
}

enum EquipmentType: String, CaseIterable {
    case barbell, dumbbell, cable, machine, kettlebells
    case bodyOnly = "body only", bands, medicineBall = "medicine ball"
    case exerciseBall = "exercise ball", foamRoll = "foam roll"
    case ezCurlBar = "e-z curl bar", other
    
    var displayName: String {
        switch self {
        case .bodyOnly: return "Bodyweight"
        case .ezCurlBar: return "EZ Curl Bar"
        default: return rawValue.capitalized
        }
    }
}
