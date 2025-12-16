import SwiftUI

struct SettingsView: View {
    @AppStorage("weightUnit") private var weightUnit = "lbs"
    @AppStorage("hapticFeedback") private var hapticFeedback = true
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Units") {
                    Picker("Weight Unit", selection: $weightUnit) {
                        Text("LBS").tag("lbs")
                        Text("KG").tag("kg")
                    }
                }
                Section("Feedback") {
                    Toggle("Haptic Feedback", isOn: $hapticFeedback)
                }
                Section("About") {
                    HStack { Text("Version"); Spacer(); Text("1.0.0").foregroundStyle(.secondary) }
                    Text("IronLog uses the open source free-exercise-db with 800+ exercises.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
        }
    }
}
