import SwiftUI
import SwiftData
import Charts

struct ProgressTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BodyweightEntry.date, order: .reverse) private var weights: [BodyweightEntry]
    @Query(sort: \WorkoutSession.startedAt, order: .reverse) private var sessions: [WorkoutSession]
    
    @State private var showingAddWeight = false
    @State private var showingWeightList = false
    @State private var newWeight = ""
    @State private var entryToDelete: BodyweightEntry?
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Bodyweight section
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Bodyweight").font(.headline)
                            Spacer()
                            Button { showingWeightList = true } label: {
                                Image(systemName: "list.bullet").font(.title3).foregroundStyle(.secondary)
                            }
                            Button { showingAddWeight = true } label: {
                                Image(systemName: "plus.circle.fill").font(.title2).foregroundStyle(.orange)
                            }
                        }
                        
                        if weights.count >= 2 {
                            Chart(weights.reversed()) { w in
                                LineMark(x: .value("Date", w.date), y: .value("Weight", w.weight)).foregroundStyle(.orange)
                            }
                            .chartYScale(domain: .automatic(includesZero: false))
                            .frame(height: 200)
                        } else {
                            VStack {
                                Image(systemName: "chart.line.uptrend.xyaxis").font(.system(size: 40)).foregroundStyle(.secondary)
                                Text("Add 2+ entries for chart").font(.subheadline).foregroundStyle(.secondary)
                            }
                            .frame(height: 150).frame(maxWidth: .infinity)
                        }
                        
                        if let latest = weights.first {
                            HStack {
                                Text("Current:").foregroundStyle(.secondary)
                                Text("\(String(format: "%.1f", latest.weight)) lbs").font(.title2).fontWeight(.bold)
                            }
                        }
                    }
                    .padding().background(Color(.systemBackground)).cornerRadius(16).shadow(color: .black.opacity(0.05), radius: 8, y: 4)
                    
                    // Volume section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Workout Volume").font(.headline)
                        if sessions.count >= 2 {
                            Chart(sessions.prefix(10).reversed()) { s in
                                BarMark(x: .value("Date", s.startedAt, unit: .day), y: .value("Volume", s.totalVolume)).foregroundStyle(.orange)
                            }
                            .frame(height: 150)
                        } else {
                            VStack {
                                Image(systemName: "chart.bar.fill").font(.system(size: 40)).foregroundStyle(.secondary)
                                Text("Complete workouts to track").font(.subheadline).foregroundStyle(.secondary)
                            }
                            .frame(height: 100).frame(maxWidth: .infinity)
                        }
                    }
                    .padding().background(Color(.systemBackground)).cornerRadius(16).shadow(color: .black.opacity(0.05), radius: 8, y: 4)
                }
                .padding()
            }
            .navigationTitle("Progress")
            .sheet(isPresented: $showingAddWeight) { addWeightSheet }
            .sheet(isPresented: $showingWeightList) { weightListSheet }
            .alert("Delete Entry?", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { entryToDelete = nil }
                Button("Delete", role: .destructive) {
                    if let entry = entryToDelete { modelContext.delete(entry); HapticManager.shared.buttonTap() }
                    entryToDelete = nil
                }
            } message: {
                if let entry = entryToDelete {
                    Text("Delete \(String(format: "%.1f", entry.weight)) lbs from \(entry.date.formatted(date: .abbreviated, time: .omitted))?")
                }
            }
        }
    }
    
    private var addWeightSheet: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Enter your weight").font(.headline)
                HStack {
                    TextField("0", text: $newWeight).keyboardType(.decimalPad).font(.system(size: 48, weight: .bold)).multilineTextAlignment(.center).frame(maxWidth: 150)
                    Text("lbs").font(.title).foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.top, 40)
            .navigationTitle("Log Weight").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showingAddWeight = false; newWeight = "" } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let w = Double(newWeight) { modelContext.insert(BodyweightEntry(weight: w)); HapticManager.shared.setCompleted() }
                        showingAddWeight = false; newWeight = ""
                    }.disabled(newWeight.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    private var weightListSheet: some View {
        NavigationStack {
            List {
                ForEach(weights) { entry in
                    HStack {
                        Text(entry.date, style: .date)
                        Spacer()
                        Text("\(String(format: "%.1f", entry.weight)) lbs").fontWeight(.medium)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            entryToDelete = entry
                            showingDeleteAlert = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle("Weight History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { showingWeightList = false } }
            }
        }
    }
}
