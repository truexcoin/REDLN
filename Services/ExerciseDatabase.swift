import Foundation
import Combine

@MainActor
class ExerciseDatabase: ObservableObject {
    static let shared = ExerciseDatabase()
    
    @Published private(set) var exercises: [Exercise] = []
    @Published private(set) var customExercises: [Exercise] = []
    @Published private(set) var isLoaded = false
    
    private let customExercisesKey = "IronLog_CustomExercises"
    
    private init() {
        // Load immediately from static code - ZERO LAG
        self.exercises = ExerciseData.all
        loadCustomExercises()
        
        // Combine static + custom
        self.exercises.append(contentsOf: customExercises)
        self.isLoaded = true
        
        print("[IronLog] ✅ ExerciseDatabase loaded instantly from static code (\(self.exercises.count) exercises)")
    }
    
    // MARK: - Custom Exercises
    
    func addCustomExercise(id: String, name: String, muscle: String = "other", equipment: String = "other") {
        let exercise = Exercise(
            id: id,
            name: name,
            force: nil,
            level: "beginner",
            mechanic: nil,
            equipment: equipment,
            primaryMuscles: [muscle],
            secondaryMuscles: [],
            instructions: ["Custom exercise"],
            category: "strength",
            images: [],
            aliases: nil
        )
        
        customExercises.append(exercise)
        exercises.append(exercise)
        saveCustomExercises()
    }
    
    private func saveCustomExercises() {
        if let data = try? JSONEncoder().encode(customExercises) {
            UserDefaults.standard.set(data, forKey: customExercisesKey)
        }
    }
    
    private func loadCustomExercises() {
        if let data = UserDefaults.standard.data(forKey: customExercisesKey),
           let loaded = try? JSONDecoder().decode([Exercise].self, from: data) {
            customExercises = loaded
        }
    }
    
    // MARK: - Search
    
    func search(query: String) -> [Exercise] {
        guard !query.isEmpty else { return exercises }
        let q = query.lowercased()
        return exercises.filter { $0.searchableText.contains(q) }
    }
    
    func getExercise(byId id: String) -> Exercise? {
        exercises.first { $0.id == id }
    }
    
    var availableMuscleGroups: [String] {
        Array(Set(exercises.flatMap { $0.primaryMuscles })).sorted()
    }
    
    var availableEquipment: [String] {
        Array(Set(exercises.compactMap { $0.equipment })).sorted()
    }
}
