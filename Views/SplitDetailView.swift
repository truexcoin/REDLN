import SwiftUI
import SwiftData

struct SplitDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let split: WorkoutSplit
    
    @State private var exercises: [SplitExercise] = []
    @State private var showingExercisePicker = false
    @State private var selectedExercises: [Exercise] = []
    @State private var workoutManager = WorkoutManager.shared
    
    var body: some View {
        List {
            Section {
                ForEach($exercises) { $exercise in
                    ExerciseEditRow(exercise: $exercise)
                }
                .onMove { from, to in
                    exercises.move(fromOffsets: from, toOffset: to)
                    updateOrderIndices()
                }
                .onDelete { offsets in
                    deleteExercises(at: offsets)
                }
                
                Button { showingExercisePicker = true } label: {
                    Label("Add Exercise", systemImage: "plus.circle.fill")
                        .foregroundStyle(.orange)
                }
            } header: {
                Text("Exercises")
            } footer: {
                Text("Swipe to delete. Drag to reorder.")
            }
        }
        .navigationTitle(split.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { EditButton() }
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                startWorkout()
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Start Workout")
                }
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(.orange)
                .cornerRadius(16)
            }
            .disabled(exercises.isEmpty || workoutManager.isWorkoutActive)
            .opacity(exercises.isEmpty || workoutManager.isWorkoutActive ? 0.5 : 1)
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
            .background(.ultraThinMaterial)
        }
        .sheet(isPresented: $showingExercisePicker) {
            ExerciseSearchView(selectedExercises: $selectedExercises)
        }
        .onChange(of: selectedExercises) { _, newValue in
            addNewExercises(from: newValue)
        }
        .onAppear {
            loadExercises()
        }
        .onDisappear {
            try? modelContext.save()
        }
    }
    
    private func startWorkout() {
        workoutManager.startWorkout(split: split, exercises: exercises, context: modelContext)
        // Navigate back so mini-bar is visible
        dismiss()
    }
    
    private func loadExercises() {
        var loaded = split.exercises
        
        if loaded.isEmpty {
            let targetId = split.id
            let descriptor = FetchDescriptor<SplitExercise>(
                predicate: #Predicate { $0.splitId == targetId }
            )
            loaded = (try? modelContext.fetch(descriptor)) ?? []
        }
        
        exercises = loaded.sorted { $0.orderIndex < $1.orderIndex }
    }
    
    private func addNewExercises(from newExercises: [Exercise]) {
        for ex in newExercises {
            if !exercises.contains(where: { $0.exerciseId == ex.id }) {
                let newIndex = exercises.count
                let splitEx = SplitExercise(
                    exerciseId: ex.id,
                    orderIndex: newIndex,
                    name: ex.name,
                    muscle: ex.primaryMuscle ?? "",
                    equipment: ex.equipment ?? "",
                    splitId: split.id,
                    goalSets: 3,
                    goalReps: 10
                )
                modelContext.insert(splitEx)
                splitEx.split = split
                split.exercises.append(splitEx)
                exercises.append(splitEx)
            }
        }
    }
    
    private func deleteExercises(at offsets: IndexSet) {
        for index in offsets {
            let exercise = exercises[index]
            modelContext.delete(exercise)
        }
        exercises.remove(atOffsets: offsets)
        updateOrderIndices()
    }
    
    private func updateOrderIndices() {
        for (index, exercise) in exercises.enumerated() {
            exercise.orderIndex = index
        }
    }
}

struct ExerciseEditRow: View {
    @Binding var exercise: SplitExercise
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(exercise.name)
                    .font(.headline)
                Spacer()
                if !exercise.primaryMuscle.isEmpty {
                    Text(exercise.primaryMuscle.capitalized)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.orange.opacity(0.2))
                        .foregroundStyle(.orange)
                        .clipShape(Capsule())
                }
            }
            
            HStack(spacing: 0) {
                VStack(alignment: .center, spacing: 4) {
                    Text("SETS")
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        Stepper("", value: Binding(
                            get: { exercise.goalSets ?? 3 },
                            set: { exercise.goalSets = $0 }
                        ), in: 1...10)
                        .labelsHidden()
                        .fixedSize()
                        
                        Text("\(exercise.goalSets ?? 3)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.orange)
                            .frame(width: 28)
                    }
                }
                
                Spacer()
                
                Text("×")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Text("REPS")
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        Stepper("", value: Binding(
                            get: { exercise.goalReps ?? 10 },
                            set: { exercise.goalReps = $0 }
                        ), in: 1...30)
                        .labelsHidden()
                        .fixedSize()
                        
                        Text("\(exercise.goalReps ?? 10)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.orange)
                            .frame(width: 28)
                    }
                }
            }
            .padding(.vertical, 4)
        }
        .padding(.vertical, 6)
    }
}
