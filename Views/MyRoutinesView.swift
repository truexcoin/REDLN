import SwiftUI
import SwiftData

struct MyRoutinesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkoutSplit.createdAt, order: .reverse) private var splits: [WorkoutSplit]
    
    @State private var showingNewSplit = false
    @State private var splitToDelete: WorkoutSplit?
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            Group {
                if splits.isEmpty {
                    emptyState
                } else {
                    splitsList
                }
            }
            .navigationTitle("My Routines")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingNewSplit = true } label: { Image(systemName: "plus.circle.fill").font(.title2) }
                }
            }
            .sheet(isPresented: $showingNewSplit) { SplitBuilderView() }
            .alert("Delete Routine?", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { splitToDelete = nil }
                Button("Delete", role: .destructive) {
                    if let split = splitToDelete { modelContext.delete(split) }
                    splitToDelete = nil
                }
            } message: {
                if let split = splitToDelete { Text("Delete \"\(split.name)\"?") }
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 24) {
            Image(systemName: "dumbbell.fill").font(.system(size: 80)).foregroundStyle(.orange.opacity(0.6))
            Text("No Routines Yet").font(.title).fontWeight(.bold)
            Text("Create your first workout split").foregroundStyle(.secondary)
            Button { showingNewSplit = true } label: {
                Label("Create Split", systemImage: "plus").font(.headline).padding(.horizontal, 24).padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent).tint(.orange)
        }
    }
    
    private var splitsList: some View {
        List {
            ForEach(splits) { split in
                NavigationLink(destination: SplitDetailView(split: split)) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(split.name).font(.headline)
                        Text("\(split.exercises.count) exercises").font(.subheadline).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) { splitToDelete = split; showingDeleteAlert = true } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
    }
}
