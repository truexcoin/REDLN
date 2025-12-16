import SwiftUI
import SwiftData

struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var workoutManager = WorkoutManager.shared
    @State private var showingFinish = false
    
    var body: some View {
        NavigationStack {
            Group {
                if workoutManager.sortedExercises.isEmpty {
                    ContentUnavailableView("No Exercises", systemImage: "dumbbell.fill", description: Text("This workout has no exercises."))
                } else {
                    ScrollView {
                        LazyVStack(spacing: 24) {
                            ForEach(workoutManager.sortedExercises) { exercise in
                                ExerciseCardView(
                                    exercise: exercise,
                                    sets: Binding(
                                        get: { workoutManager.exerciseSets[exercise.exerciseId] ?? [] },
                                        set: { workoutManager.exerciseSets[exercise.exerciseId] = $0 }
                                    )
                                ) { entry in
                                    workoutManager.completeSet(exercise: exercise, entry: entry, context: modelContext)
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle(workoutManager.activeSplit?.name ?? "Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Minimize") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) { 
                    Button("Finish") { showingFinish = true }
                        .fontWeight(.bold)
                }
            }
            .alert("Finish Workout?", isPresented: $showingFinish) {
                Button("Cancel", role: .cancel) {}
                Button("Finish") {
                    workoutManager.finishWorkout(context: modelContext)
                    dismiss()
                }
            }
        }
    }
}

struct SetEntry: Identifiable {
    let id = UUID()
    var weight: Double
    var reps: Int
}

struct ExerciseCardView: View {
    let exercise: SplitExercise
    @Binding var sets: [SetEntry]
    let onComplete: (SetEntry) -> Void
    
    @State private var weight = ""
    @State private var reps = ""
    
    private var goalProgress: (current: Int, goal: Int)? {
        guard let goalSets = exercise.goalSets, goalSets > 0 else { return nil }
        return (sets.count, goalSets)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(exercise.name).font(.title3).fontWeight(.bold)
                Spacer()
                if let progress = goalProgress {
                    Text("\(progress.current)/\(progress.goal) sets")
                        .font(.headline)
                        .foregroundStyle(progress.current >= progress.goal ? .green : .orange)
                } else {
                    Text("\(sets.count) sets").font(.headline).foregroundStyle(.orange)
                }
            }
            
            if let goalReps = exercise.goalReps, goalReps > 0 {
                HStack {
                    Image(systemName: "target").foregroundStyle(.blue)
                    Text("Goal: \(goalReps) reps/set").font(.subheadline).foregroundStyle(.blue)
                }
                .padding(8).background(Color.blue.opacity(0.1)).cornerRadius(8)
            }
            
            if let lw = exercise.lastWeight, let lr = exercise.lastReps {
                HStack {
                    Image(systemName: "clock.arrow.circlepath").foregroundStyle(.secondary)
                    Text("Last: \(Int(lw)) lbs × \(lr)").font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(8).background(Color(.secondarySystemGroupedBackground)).cornerRadius(8)
            }
            
            if !exercise.primaryMuscle.isEmpty {
                Text(exercise.primaryMuscle.capitalized).font(.caption)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(.orange.opacity(0.2)).foregroundStyle(.orange).clipShape(Capsule())
            }
            
            ForEach(Array(sets.enumerated()), id: \.element.id) { i, s in
                HStack {
                    Text("Set \(i+1)").font(.subheadline).foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(s.weight)) lbs × \(s.reps)").font(.headline)
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                }
            }
            
            Divider()
            
            HStack(spacing: 16) {
                VStack(spacing: 4) {
                    Text("Weight (lbs)").font(.caption).foregroundStyle(.secondary)
                    TextField("0", text: $weight).keyboardType(.decimalPad).font(.title2).fontWeight(.bold)
                        .multilineTextAlignment(.center).frame(width: 100, height: 50)
                        .background(Color(.secondarySystemGroupedBackground)).cornerRadius(10)
                }
                VStack(spacing: 4) {
                    Text("Reps").font(.caption).foregroundStyle(.secondary)
                    TextField("0", text: $reps).keyboardType(.numberPad).font(.title2).fontWeight(.bold)
                        .multilineTextAlignment(.center).frame(width: 100, height: 50)
                        .background(Color(.secondarySystemGroupedBackground)).cornerRadius(10)
                }
                Spacer()
                Button {
                    guard let w = Double(weight), let r = Int(reps) else { return }
                    onComplete(SetEntry(weight: w, reps: r))
                } label: {
                    Image(systemName: "checkmark").font(.title2).fontWeight(.bold)
                        .foregroundStyle(.white).frame(width: 60, height: 60).background(.orange).clipShape(Circle())
                }
                .disabled(weight.isEmpty || reps.isEmpty).opacity(weight.isEmpty || reps.isEmpty ? 0.5 : 1)
            }
        }
        .padding(20).background(Color(.systemBackground)).cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, y: 4)
        .onAppear { loadDefaults() }
    }
    
    private func loadDefaults() {
        if let lw = exercise.lastWeight { weight = String(Int(lw)) }
        if let goalReps = exercise.goalReps, goalReps > 0 {
            reps = String(goalReps)
        } else if let lr = exercise.lastReps {
            reps = String(lr)
        }
    }
}
