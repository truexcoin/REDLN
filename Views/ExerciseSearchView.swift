import SwiftUI

struct ExerciseSearchView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var exerciseDatabase = ExerciseDatabase.shared // Only loads when this view opens
    
    @Binding var selectedExercises: [Exercise]
    @State private var searchText = ""
    @State private var selectedMuscle: String?
    @State private var displayLimit = 50
    @State private var showingAddCustom = false
    @State private var customExerciseName = ""
    
    private var selectedIds: Set<String> {
        Set(selectedExercises.map { $0.id })
    }
    
    private var filtered: [Exercise] {
        var results = searchText.isEmpty ? exerciseDatabase.exercises : exerciseDatabase.search(query: searchText)
        if let muscle = selectedMuscle { results = results.filter { $0.primaryMuscles.contains(muscle) } }
        return results
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if !exerciseDatabase.isLoaded {
                    VStack(spacing: 16) {
                        ProgressView()
                        Text("Loading exercises...").foregroundStyle(.secondary)
                    }
                } else {
                    exerciseList
                }
            }
            .searchable(text: $searchText, prompt: "Search exercises...")
            .onChange(of: searchText) { _, _ in displayLimit = 50 }
            .navigationTitle("Add Exercises")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { showingAddCustom = true } label: { Image(systemName: "plus") }
                }
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .sheet(isPresented: $showingAddCustom) { addCustomSheet }
        }
    }
    
    private var exerciseList: some View {
        VStack(spacing: 0) {
            // Filter chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Menu {
                        Button("All") { selectedMuscle = nil; displayLimit = 50 }
                        Divider()
                        ForEach(exerciseDatabase.availableMuscleGroups, id: \.self) { m in
                            Button(m.capitalized) { selectedMuscle = m; displayLimit = 50 }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "figure.arms.open")
                            Text(selectedMuscle?.capitalized ?? "Muscle")
                            Image(systemName: "chevron.down").font(.caption2)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(selectedMuscle != nil ? .orange : Color(.secondarySystemGroupedBackground))
                        .foregroundStyle(selectedMuscle != nil ? .white : .primary)
                        .clipShape(Capsule())
                    }
                    
                    if !searchText.isEmpty || selectedMuscle != nil {
                        Text("\(filtered.count) results").font(.caption).foregroundStyle(.secondary)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            
            List {
                if !searchText.isEmpty && filtered.isEmpty {
                    Section {
                        Button {
                            customExerciseName = searchText
                            showingAddCustom = true
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle.fill").foregroundStyle(.orange).font(.title2)
                                VStack(alignment: .leading) {
                                    Text("Add Custom Exercise").font(.headline)
                                    Text("Create \"\(searchText)\"").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                    } header: { Text("No exercises found") }
                }
                
                ForEach(Array(filtered.prefix(displayLimit))) { ex in
                    Button {
                        toggleExercise(ex)
                        HapticManager.shared.selectionChanged()
                    } label: {
                        HStack(spacing: 16) {
                            Image(systemName: selectedIds.contains(ex.id) ? "checkmark.circle.fill" : "circle")
                                .font(.title2).foregroundStyle(selectedIds.contains(ex.id) ? .orange : .secondary)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(ex.name).font(.headline).foregroundStyle(.primary)
                                HStack(spacing: 4) {
                                    if let muscle = ex.primaryMuscle {
                                        Text(muscle.capitalized).font(.caption).padding(.horizontal, 6).padding(.vertical, 2)
                                            .background(.orange.opacity(0.2)).foregroundStyle(.orange).clipShape(Capsule())
                                    }
                                    if let equipment = ex.equipment {
                                        Text(equipment.capitalized).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            Spacer()
                        }
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                
                if displayLimit < filtered.count {
                    Button { displayLimit += 50 } label: {
                        HStack {
                            Spacer()
                            Text("Load More (\(filtered.count - displayLimit) remaining)").font(.subheadline).foregroundStyle(.orange)
                            Spacer()
                        }
                        .padding(.vertical, 12)
                    }
                }
            }
            .listStyle(.plain)
        }
    }
    
    private func toggleExercise(_ exercise: Exercise) {
        if let i = selectedExercises.firstIndex(where: { $0.id == exercise.id }) {
            selectedExercises.remove(at: i)
        } else {
            selectedExercises.append(exercise)
        }
    }
    
    private var addCustomSheet: some View {
        NavigationStack {
            Form {
                Section("Exercise Name") {
                    TextField("e.g., My Custom Exercise", text: $customExerciseName).font(.headline)
                }
            }
            .navigationTitle("Add Custom Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingAddCustom = false; customExerciseName = "" }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { addCustomExercise() }
                        .disabled(customExerciseName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    private func addCustomExercise() {
        let name = customExerciseName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        
        let customId = "custom_\(UUID().uuidString.prefix(8))"
        exerciseDatabase.addCustomExercise(id: customId, name: name)
        
        if let ex = exerciseDatabase.getExercise(byId: customId) {
            selectedExercises.append(ex)
        }
        
        HapticManager.shared.setCompleted()
        showingAddCustom = false
        customExerciseName = ""
    }
}
