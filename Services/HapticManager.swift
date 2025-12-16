import UIKit

@MainActor
class HapticManager {
    static let shared = HapticManager()
    
    private let impact = UIImpactFeedbackGenerator(style: .medium)
    private let notification = UINotificationFeedbackGenerator()
    private let selectionGen = UISelectionFeedbackGenerator()
    
    private init() {
        impact.prepare()
        notification.prepare()
        selectionGen.prepare()
    }
    
    func setCompleted() { notification.notificationOccurred(.success) }
    func buttonTap() { impact.impactOccurred() }
    func selectionChanged() { selectionGen.selectionChanged() }
    func workoutStarted() { impact.impactOccurred() }
    func workoutCompleted() { notification.notificationOccurred(.success) }
    
    /// Special haptic pattern for PR achievements
    func prAchieved() {
        // Triple notification for celebration effect
        notification.notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            self?.notification.notificationOccurred(.success)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) { [weak self] in
            self?.notification.notificationOccurred(.success)
        }
    }
}
