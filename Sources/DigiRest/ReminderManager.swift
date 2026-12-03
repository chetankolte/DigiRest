import Foundation
import Combine
import UserNotifications

@MainActor
final class ReminderManager: ObservableObject {
    @Published private(set) var isRunning = false
    @Published private(set) var startedAt: Date?
    @Published private(set) var statusMessage = "Ready for a screen break?"

    private let interval: TimeInterval = 20 * 60
    private let notificationID = "digirest.twenty-minute-reminder"
    private let notificationCenter = UNUserNotificationCenter.current()

    func start() {
        guard !isRunning else { return }

        Task {
            do {
                let granted = try await notificationCenter.requestAuthorization(
                    options: [.alert, .sound]
                )

                guard granted else {
                    statusMessage = "Notifications are disabled. Allow them in System Settings to use reminders."
                    return
                }

                let content = UNMutableNotificationContent()
                content.title = "Time for an eye break 👀"
                content.body = "Look at something about 20 feet away for 20 seconds."
                content.sound = .default

                let trigger = UNTimeIntervalNotificationTrigger(
                    timeInterval: interval,
                    repeats: true
                )

                let request = UNNotificationRequest(
                    identifier: notificationID,
                    content: content,
                    trigger: trigger
                )

                try await notificationCenter.add(request)

                startedAt = Date()
                isRunning = true
                statusMessage = "Your reminders are on. Look after those eyes."
            } catch {
                statusMessage = "Couldn't schedule notifications. Please try again."
                print("DigiRest notification error: \(error.localizedDescription)")
            }
        }
    }

    func pause() {
        notificationCenter.removePendingNotificationRequests(
            withIdentifiers: [notificationID]
        )
        isRunning = false
        startedAt = nil
        statusMessage = "Reminders paused. Take a break whenever you need."
    }

    func reset() {
        guard isRunning else { return }
        notificationCenter.removePendingNotificationRequests(
            withIdentifiers: [notificationID]
        )
        isRunning = false
        startedAt = nil
        start()
    }

    func remainingSeconds(at date: Date) -> Int {
        guard isRunning, let startedAt else {
            return Int(interval)
        }

        let elapsed = max(0, date.timeIntervalSince(startedAt))
        let positionInCycle = elapsed.truncatingRemainder(dividingBy: interval)
        return max(0, Int(ceil(interval - positionInCycle)))
    }

    func progress(at date: Date) -> Double {
        guard isRunning else { return 0 }
        let remaining = Double(remainingSeconds(at: date))
        return min(1, max(0, 1 - remaining / interval))
    }

    func formattedTime(at date: Date) -> String {
        let seconds = remainingSeconds(at: date)
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}
