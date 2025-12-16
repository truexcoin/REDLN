import SwiftUI
import SwiftData

// Wrapper to track exercise with its goal settings
struct ExerciseWithGoal: Identifiable {
    let exercise: Exercise
    var goalSets: Int = 3
    var goalReps: Int = 10
    
    var id: String { exercise.id }
}

struct SplitBuilderView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var splitName = ""
    @State private var exercisesWithGoals: [ExerciseWithGoal] = []
    @State private var showingExercisePicker = false
    @State private var selectedExercises: [Exercise] = [] // Binding for picker
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Split Name") { 
                    TextField("e.g., Push Day", text: $splitName) 
                }
                
                Section("Exercises") {
                    ForEach($exercisesWithGoals) { $exWithGoal in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(exWithGoal.exercise.name).fontWeight(.medium)
                                Spacer()
                                if let muscle = exWithGoal.exercise.primaryMuscle {
                                    Text(muscle.capitalized).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            
                            HStack(spacing: 16) {
                                HStack {
                                    Text("Sets:").font(.caption).foregroundStyle(.secondary).fixedSize()
                                    Stepper("\(exWithGoal.goalSets)", value: $exWithGoal.goalSets, in: 1...10)
                                        .labelsHidden()
                                    Text("\(exWithGoal.goalSets)").font(.headline).frame(width: 24)
                                }
                                
                                HStack {
                                    Text("Reps:").font(.caption).foregroundStyle(.secondary).fixedSize()
                                    Stepper("\(exWithGoal.goalReps)", value: $exWithGoal.goalReps, in: 1...30)
                                        .labelsHidden()
                                    Text("\(exWithGoal.goalReps)").font(.headline).frame(width: 24)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onMove { exercisesWithGoals.move(fromOffsets: $0, toOffset: $1) }
                    .onDelete { exercisesWithGoals.remove(atOffsets: $0) }
                    
                    Button { showingExercisePicker = true } label: {
                        Label("Add Exercises", systemImage: "plus")
                    }
                }
            }
            .navigationTitle("New Split")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveSplit() }
                        .disabled(splitName.trimmingCharacters(in: .whitespaces).isEmpty || exercisesWithGoals.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) { EditButton() }
            }
            .sheet(isPresented: $showingExercisePicker) {
                ExerciseSearchView(selectedExercises: $selectedExercises)
            }
            .onChange(of: selectedExercises) { _, newValue in
                // Add any newly selected exercises
                for ex in newValue {
                    if !exercisesWithGoals.contains(where: { $0.exercise.id == ex.id }) {
                        exercisesWithGoals.append(ExerciseWithGoal(exercise: ex))
                    }
                }
            }
        }
    }
    
    private func saveSplit() {
        let name = splitName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, !exercisesWithGoals.isEmpty else { return }
        
        let split = WorkoutSplit(name: name)
        modelContext.insert(split)
        
        for (index, exWithGoal) in exercisesWithGoals.enumerated() {
            let ex = exWithGoal.exercise
            let splitEx = SplitExercise(
                exerciseId: ex.id,
                orderIndex: index,
                name: ex.name,
                muscle: ex.primaryMuscle ?? "",
                equipment: ex.equipment ?? "",
                splitId: split.id,
                goalSets: exWithGoal.goalSets,
                goalReps: exWithGoal.goalReps
            )
            modelContext.insert(splitEx)
            
            splitEx.split = split
            split.exercises.append(splitEx)
        }
        
        try? modelContext.save()
        
        dismiss()
    }
}
