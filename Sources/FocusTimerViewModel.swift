import SwiftUI
import Combine
import UserNotifications

class FocusTimerViewModel: ObservableObject {
    // Current task title, persisted via UserDefaults (defaults to empty string)
    @Published var taskTitle: String = "" {
        didSet {
            UserDefaults.standard.set(taskTitle, forKey: "savedTaskTitle")
        }
    }
    
    // Time tracking in seconds
    @Published var timeRemaining: TimeInterval = 25 * 60
    @Published var duration: TimeInterval = 25 * 60
    @Published var isRunning: Bool = false
    
    private var timer: AnyCancellable?
    
    // Calculated properties
    var progress: Double {
        guard duration > 0 else { return 0 }
        return (duration - timeRemaining) / duration
    }
    
    var timeString: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var activePresetLabel: String? {
        let mins = duration / 60
        if mins == 15 { return "15 min" }
        if mins == 25 { return "25 min" }
        if mins == 50 { return "50 min" }
        // For custom inputs
        if mins == floor(mins) {
            return "\(Int(mins)) min"
        }
        return String(format: "%.1f min", mins)
    }
    
    init() {
        // Load initial state, default to empty string
        self.taskTitle = UserDefaults.standard.string(forKey: "savedTaskTitle") ?? ""
        let savedDuration = UserDefaults.standard.double(forKey: "savedDuration")
        // Ensure saved duration is clamped between 1 and 180 mins
        let clampedDuration = savedDuration > 0 ? max(60, min(180 * 60, savedDuration)) : 25 * 60
        self.duration = clampedDuration
        self.timeRemaining = clampedDuration
    }
    
    func start() {
        guard !isRunning else { return }
        isRunning = true
        
        timer = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }
    
    func pause() {
        isRunning = false
        timer?.cancel()
        timer = nil
    }
    
    func reset() {
        pause()
        timeRemaining = duration
    }
    
    func setPreset(minutes: Double) {
        // Clamp preset/custom values between 1 and 180 mins
        let clampedMins = max(1, min(180, minutes))
        let secs = clampedMins * 60
        UserDefaults.standard.set(secs, forKey: "savedDuration")
        duration = secs
        reset()
    }
    
    func updateCustomDuration(minutes: Double) {
        setPreset(minutes: minutes)
    }
    
    private func tick() {
        if timeRemaining > 0 {
            timeRemaining -= 1
        } else {
            // Session complete!
            pause()
            playAlertSound()
            sendLocalNotification()
        }
    }
    
    func playAlertSound() {
        if let sound = NSSound(named: "Glass") {
            sound.play()
        } else {
            NSSound.beep()
        }
    }
    
    func sendLocalNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Session Completed! 🎉"
        content.body = taskTitle.isEmpty ? "Your focus session is finished." : "You stayed focused on: \"\(taskTitle)\""
        content.sound = UNNotificationSound.default
        
        let request = UNNotificationRequest(
            identifier: "FocusBarSessionComplete",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error showing notification: \(error.localizedDescription)")
            }
        }
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }
}
