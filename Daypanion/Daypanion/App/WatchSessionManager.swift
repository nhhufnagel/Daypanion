import Foundation
import WatchConnectivity

// Lightweight DTO sent to the watch — no full Habit complexity needed there
struct WatchHabitDTO: Codable {
    let id: String
    let name: String
    let isPositive: Bool
    let isDoneToday: Bool
}

@MainActor
class WatchSessionManager: NSObject, ObservableObject {
    static let shared = WatchSessionManager()

    @Published var isReachable = false

    override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // Called by HabitStore whenever habits change
    func syncHabits(_ habits: [Habit]) {
        guard WCSession.isSupported(),
              WCSession.default.activationState == .activated else { return }

        let today = Date.now
        let dtos = habits.map {
            WatchHabitDTO(id: $0.id.uuidString,
                          name: $0.name,
                          isPositive: $0.isPositive,
                          isDoneToday: $0.isCompleted(on: today))
        }

        guard let data = try? JSONEncoder().encode(dtos) else { return }
        let context: [String: Any] = ["habits": data, "date": Habit.dateKey(today)]

        try? WCSession.default.updateApplicationContext(context)
    }
}

// MARK: - WCSessionDelegate (iOS side)
extension WatchSessionManager: WCSessionDelegate {
    nonisolated func session(_ session: WCSession,
                             activationDidCompleteWith activationState: WCSessionActivationState,
                             error: Error?) {
        Task { @MainActor in
            isReachable = session.isReachable
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in
            isReachable = session.isReachable
        }
    }

    // Receive toggle events from the watch
    nonisolated func session(_ session: WCSession,
                             didReceiveMessage message: [String: Any]) {
        guard let idString = message["habitId"] as? String,
              let id = UUID(uuidString: idString),
              let dateStr = message["date"] as? String
        else { return }

        Task { @MainActor in
            HabitStore.shared.toggleById(id, dateKey: dateStr)
        }
    }

    // Required on iOS
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
}
