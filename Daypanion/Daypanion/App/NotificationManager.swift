import UserNotifications
import Foundation

@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    @Published var isAuthorized = false

    private let notifID = "daypanion.daily.reminder"
    private let defaults = UserDefaults(suiteName: "group.com.daypanion.app") ?? .standard

    var isEnabled: Bool {
        get { defaults.bool(forKey: "notification.enabled") }
        set { defaults.set(newValue, forKey: "notification.enabled") }
    }

    var reminderTime: Date {
        get {
            if let stored = defaults.object(forKey: "notification.time") as? Date { return stored }
            // Default: 8:00 AM
            return Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: .now)!
        }
        set { defaults.set(newValue, forKey: "notification.time") }
    }

    func checkAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
            return granted
        } catch {
            return false
        }
    }

    func schedule(habitNames: [String]) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [notifID])
        guard isEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = "Daypanion"
        content.body = habitNames.isEmpty
            ? "Time to check your habits."
            : "Habits to check: \(habitNames.prefix(3).joined(separator: " · "))"
        content.sound = .default

        let comps = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let request = UNNotificationRequest(identifier: notifID, content: content, trigger: trigger)
        center.add(request)
    }

    func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notifID])
    }
}
