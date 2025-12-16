import SwiftUI

struct ContentView: View {
    @State private var workoutManager = WorkoutManager.shared
    @State private var showingActiveWorkout = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView {
                MyRoutinesView()
                    .tabItem { Label("Routines", systemImage: "dumbbell.fill") }
                
                ProgressTabView()
                    .tabItem { Label("Progress", systemImage: "chart.line.uptrend.xyaxis") }
                
                PRView()
                    .tabItem { Label("PRs", systemImage: "trophy.fill") }

                HistoryView()
                    .tabItem { Label("History", systemImage: "clock.fill") }
                
                SettingsView()
                    .tabItem { Label("Settings", systemImage: "gearshape.fill") }
            }
            .tint(.orange)
            
            // Floating workout mini-bar
            if workoutManager.isWorkoutActive {
                WorkoutMiniBar(showingFullWorkout: $showingActiveWorkout)
                    .padding(.bottom, 58) // Above tab bar with breathing room
            }
        }
        .fullScreenCover(isPresented: $showingActiveWorkout) {
            ActiveWorkoutView()
        }
    }
}

struct WorkoutMiniBar: View {
    @State private var workoutManager = WorkoutManager.shared
    @Binding var showingFullWorkout: Bool
    
    var body: some View {
        Button {
            showingFullWorkout = true
        } label: {
            HStack {
                // Pulsing indicator
                Circle()
                    .fill(.green)
                    .frame(width: 10, height: 10)
                    .overlay(
                        Circle()
                            .stroke(.green.opacity(0.5), lineWidth: 2)
                            .scaleEffect(1.5)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(workoutManager.activeSplit?.name ?? "Workout")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    
                    Text("\(workoutManager.totalSetsCompleted) sets completed")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.up.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.orange)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
        }
        .padding(.horizontal, 16)
    }
}
