import SwiftUI
import SwiftData

struct PRView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PersonalRecord.date, order: .reverse) private var allPRs: [PersonalRecord]
    @State private var prManager = PRManager.shared
    
    var body: some View {
        NavigationStack {
            if allPRs.isEmpty {
                emptyState
                    .navigationTitle("Personal Records")
            } else {
                ScrollView {
                    VStack(spacing: 24) {
                        // Recent PRs Section
                        recentPRsSection
                        
                        // All-Time PRs Section
                        allTimePRsSection
                    }
                    .padding()
                }
                .navigationTitle("Personal Records")
            }
        }
        .overlay {
            // PR Celebration overlay
            if prManager.showCelebration {
                PRCelebrationView(prs: prManager.recentlyDetectedPRs) {
                    prManager.dismissCelebration()
                }
            }
        }
    }
    
    // MARK: - Recent PRs (Last 30 days)
    private var recentPRsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.orange)
                Text("Recent PRs")
                    .font(.headline)
                Spacer()
                Text("Last 30 days")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            let recentPRs = allPRs.filter {
                $0.date > Calendar.current.date(byAdding: .day, value: -30, to: Date())!
            }
            
            if recentPRs.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "trophy")
                            .font(.system(size: 30))
                            .foregroundStyle(.secondary)
                        Text("No recent PRs")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 24)
                    Spacer()
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(recentPRs.prefix(10)) { pr in
                            PRCard(pr: pr)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
    
    // MARK: - All-Time PRs
    private var allTimePRsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "trophy.fill")
                    .foregroundStyle(.yellow)
                Text("All-Time Records")
                    .font(.headline)
            }
            
            // Group by exercise
            let grouped = Dictionary(grouping: allPRs) { $0.exerciseName }
            let sortedExercises = grouped.keys.sorted()
            
            ForEach(sortedExercises, id: \.self) { exerciseName in
                if let prs = grouped[exerciseName] {
                    ExercisePRRow(exerciseName: exerciseName, prs: prs)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 24) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("No Personal Records Yet")
                .font(.title2)
                .fontWeight(.bold)
            Text("Complete workouts to start tracking your PRs!")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

// MARK: - PR Card (for recent PRs carousel)
struct PRCard: View {
    let pr: PersonalRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(pr.type.emoji)
                Text(pr.type.displayName)
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            
            Text(pr.exerciseName)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(2)
            
            Text(pr.displayValue)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.orange)
            
            if let improvement = pr.improvementDisplay {
                Text(improvement)
                    .font(.caption)
                    .foregroundStyle(.green)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(.green.opacity(0.2))
                    .cornerRadius(4)
            }
            
            Text(pr.date, style: .date)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(width: 150, height: 160)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Exercise PR Row
struct ExercisePRRow: View {
    let exerciseName: String
    let prs: [PersonalRecord]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(exerciseName)
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack(spacing: 16) {
                ForEach(PRType.allCases, id: \.self) { type in
                    if let pr = prs.first(where: { $0.type == type }) {
                        VStack(spacing: 4) {
                            Text(type.emoji)
                                .font(.title3)
                            Text(pr.displayValue)
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(10)
    }
}

// MARK: - PR Celebration View
struct PRCelebrationView: View {
    let prs: [PersonalRecord]
    let onDismiss: () -> Void
    
    @State private var showContent = false
    @State private var confettiCounter = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            
            VStack(spacing: 24) {
                // Trophy icon with animation
                Image(systemName: "trophy.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.yellow)
                    .scaleEffect(showContent ? 1.0 : 0.5)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: showContent)
                
                Text("🎉 NEW PR! 🎉")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                
                // Show PR details
                ForEach(prs) { pr in
                    VStack(spacing: 4) {
                        Text(pr.exerciseName)
                            .font(.headline)
                            .foregroundStyle(.white)
                        
                        HStack {
                            Text(pr.type.emoji)
                            Text(pr.displayValue)
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundStyle(.orange)
                        }
                        
                        if let improvement = pr.improvementDisplay {
                            Text("↑ \(improvement)")
                                .font(.subheadline)
                                .foregroundStyle(.green)
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                }
                
                Button {
                    onDismiss()
                } label: {
                    Text("Awesome!")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.orange)
                    .cornerRadius(12)
                }
                .padding(.horizontal, 40)
            }
            .padding()
            .onAppear {
                showContent = true
            }
        }
        .transition(.opacity)
    }
}
