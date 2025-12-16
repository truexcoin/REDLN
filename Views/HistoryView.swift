import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkoutSession.startedAt, order: .reverse) private var sessions: [WorkoutSession]
    
    @State private var selectedSession: WorkoutSession?
    @State private var sessionToDelete: WorkoutSession?
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    VStack(spacing: 24) {
                        Image(systemName: "clock.fill").font(.system(size: 60)).foregroundStyle(.secondary)
                        Text("No Workout History").font(.title2).fontWeight(.bold)
                        Text("Complete a workout to see it here").foregroundStyle(.secondary)
                    }
                } else {
                    List {
                        ForEach(sessions) { s in
                            Button { selectedSession = s } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(s.splitName).font(.headline)
                                        Text("\(s.totalSets) sets").font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text(s.startedAt, style: .date).font(.subheadline)
                                        Text("\(Int(s.totalVolume)) lbs").font(.caption).foregroundStyle(.orange)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    sessionToDelete = s
                                    showingDeleteAlert = true
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
            .alert("Delete Workout?", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { sessionToDelete = nil }
                Button("Delete", role: .destructive) {
                    if let session = sessionToDelete {
                        modelContext.delete(session)
                        HapticManager.shared.buttonTap()
                    }
                    sessionToDelete = nil
                }
            } message: {
                if let session = sessionToDelete {
                    Text("Delete \"\(session.splitName)\" from \(session.startedAt.formatted(date: .abbreviated, time: .omitted))? This cannot be undone.")
                }
            }
            .sheet(item: $selectedSession) { s in
                sessionDetailSheet(session: s)
            }
        }
    }
    
    private func sessionDetailSheet(session s: WorkoutSession) -> some View {
        NavigationStack {
            List {
                Section {
                    HStack { Text("Total Sets"); Spacer(); Text("\(s.totalSets)").fontWeight(.bold) }
                    HStack { Text("Total Volume"); Spacer(); Text("\(Int(s.totalVolume)) lbs").fontWeight(.bold).foregroundStyle(.orange) }
                    if let duration = s.durationMinutes {
                        HStack { Text("Duration"); Spacer(); Text("\(duration) min").fontWeight(.bold) }
                    }
                }
                
                // Group sets by exercise name (now stored directly)
                let grouped = Dictionary(grouping: s.sets) { $0.exerciseName }
                ForEach(Array(grouped.keys.sorted()), id: \.self) { name in
                    if let sets = grouped[name] {
                        Section(name) {
                            ForEach(sets.sorted { $0.setNumber < $1.setNumber }) { set in
                                HStack {
                                    Text("Set \(set.setNumber)").foregroundStyle(.secondary)
                                    Spacer()
                                    Text("\(Int(set.weight)) lbs × \(set.reps)").fontWeight(.medium)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(s.splitName).navigationBarTitleDisplayMode(.inline)
        }
    }
}
