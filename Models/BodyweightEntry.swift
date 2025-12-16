import Foundation
import SwiftData

@Model
final class BodyweightEntry {
    var id: UUID
    var weight: Double
    var unit: WeightUnit
    var date: Date
    
    init(weight: Double, unit: WeightUnit = .pounds, date: Date = Date()) {
        self.id = UUID()
        self.weight = weight
        self.unit = unit
        self.date = date
    }
}

enum WeightUnit: String, Codable, CaseIterable {
    case pounds = "lbs"
    case kilograms = "kg"
    var symbol: String { rawValue }
}
