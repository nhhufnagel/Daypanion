import Foundation

struct WatchHabit: Identifiable, Codable {
    let id: String
    let name: String
    let isPositive: Bool
    var isDoneToday: Bool
}
