import SwiftUI
import SwiftData
import Foundation

@main
struct IronLogApp: App {
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            WorkoutSplit.self,
            SplitExercise.self,
            WorkoutSession.self, CompletedSet.self,
            BodyweightEntry.self,
            PersonalRecord.self
        ])
        
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            print("[IronLog] ⚠️ Schema changed or corruption detected. Resetting database...")
            
            let urls = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)
            if let appSupport = urls.first {
                let storeURL = appSupport.appendingPathComponent("default.store")
                let shm = appSupport.appendingPathComponent("default.store-shm")
                let wal = appSupport.appendingPathComponent("default.store-wal")
                
                try? FileManager.default.removeItem(at: storeURL)
                try? FileManager.default.removeItem(at: shm)
                try? FileManager.default.removeItem(at: wal)
                print("[IronLog] ✅ Database reset successful")
            }
            
            do {
                return try ModelContainer(for: schema, configurations: [config])
            } catch {
                print("[IronLog] ❌ CRITICAL: Could not create ModelContainer after reset: \(error)")
                fatalError("Could not create ModelContainer after reset: \(error)")
            }
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
