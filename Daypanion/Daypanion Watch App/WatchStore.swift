import Foundation
import WatchConnectivity

class WatchStore: NSObject, ObservableObject {
    @Published var habits: [WatchHabit] = []
    @Published var lastSyncDate: String = ""

    private let defaults = UserDefaults(suiteName: "group.com.daypanion.app") ?? .standard
    private let cacheKey = "watch.habits.cache"

    override init() {
        super.init()
        loadCache()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    var positive: [WatchHabit] { habits.filter { $0.isPositive } }
    var negative: [WatchHabit] { habits.filter { !$0.isPositive } }

    func toggle(_ habit: WatchHabit) {
        guard let idx = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[idx].isDoneToday.toggle()
        saveCache()

        // Send toggle back to iPhone
        let msg: [String: Any] = [
            "habitId": habit.id,
            "date": todayKey()
        ]
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(msg, replyHandler: nil)
        } else {
            WCSession.default.transferUserInfo(msg)
        }
    }

    private func todayKey() -> String {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        return f.string(from: .now)
    }

    private func saveCache() {
        if let data = try? JSONEncoder().encode(habits) {
            defaults.set(data, forKey: cacheKey)
        }
    }

    private func loadCache() {
        guard let data = defaults.data(forKey: cacheKey),
              let decoded = try? JSONDecoder().decode([WatchHabit].self, from: data)
        else { return }
        habits = decoded
    }

    fileprivate func applyContext(_ context: [String: Any]) {
        guard let raw = context["habits"] as? Data,
              let decoded = try? JSONDecoder().decode([WatchHabit].self, from: raw)
        else { return }
        DispatchQueue.main.async {
            self.habits = decoded
            self.lastSyncDate = context["date"] as? String ?? ""
            self.saveCache()
        }
    }
}

extension WatchStore: WCSessionDelegate {
    func session(_ session: WCSession,
                 activationDidCompleteWith activationState: WCSessionActivationState,
                 error: Error?) {
        // Pull any context that arrived while the app was inactive
        let ctx = session.receivedApplicationContext
        if !ctx.isEmpty { applyContext(ctx) }
    }

    func session(_ session: WCSession,
                 didReceiveApplicationContext applicationContext: [String: Any]) {
        applyContext(applicationContext)
    }

    func session(_ session: WCSession,
                 didReceiveUserInfo userInfo: [String: Any]) {
        // The iPhone can also push via transferUserInfo if sendMessage isn't available
        applyContext(userInfo)
    }
}
