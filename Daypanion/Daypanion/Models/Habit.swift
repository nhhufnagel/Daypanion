import Foundation

struct Habit: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var isPositive: Bool = true
    var createdAt: Date = Date()
    var completions: [String: Bool] = [:]  // "yyyy-MM-dd" → true/false
    var notes: [String: String] = [:]      // "yyyy-MM-dd" → note text

    // MARK: - Completion
    func isCompleted(on date: Date) -> Bool {
        completions[Self.dateKey(date)] ?? false
    }

    mutating func toggle(on date: Date) {
        let k = Self.dateKey(date)
        completions[k] = !(completions[k] ?? false)
    }

    // MARK: - Notes
    func note(on date: Date) -> String {
        notes[Self.dateKey(date)] ?? ""
    }

    mutating func setNote(_ text: String, on date: Date) {
        let k = Self.dateKey(date)
        if text.isEmpty { notes.removeValue(forKey: k) }
        else { notes[k] = text }
    }

    // MARK: - Streak & stats
    func currentStreak() -> Int {
        let cal = Calendar.current
        var streak = 0
        var date = cal.startOfDay(for: .now)
        let origin = cal.startOfDay(for: createdAt)
        while date >= origin {
            if isGood(on: date) { streak += 1 }
            else { break }
            guard let prev = cal.date(byAdding: .day, value: -1, to: date) else { break }
            date = prev
        }
        return streak
    }

    func bestStreak() -> Int {
        let cal = Calendar.current
        let origin = cal.startOfDay(for: createdAt)
        let today  = cal.startOfDay(for: .now)
        guard today >= origin else { return 0 }
        let dayCount = cal.dateComponents([.day], from: origin, to: today).day! + 1
        var best = 0, run = 0
        for i in 0..<dayCount {
            let d = cal.date(byAdding: .day, value: i, to: origin)!
            if isGood(on: d) { run += 1; best = max(best, run) }
            else { run = 0 }
        }
        return best
    }

    func completionRate(days: Int = 30) -> Double {
        let cal = Calendar.current
        var good = 0
        for i in 0..<days {
            guard let d = cal.date(byAdding: .day, value: -i, to: .now) else { continue }
            if isGood(on: d) { good += 1 }
        }
        return Double(good) / Double(days)
    }

    // For positive: good = marked done. For negative: good = not marked (clean).
    private func isGood(on date: Date) -> Bool {
        let done = completions[Self.dateKey(date)] ?? false
        return isPositive ? done : !done
    }

    static func dateKey(_ date: Date) -> String {
        Self.keyFormatter.string(from: date)
    }

    private static let keyFormatter: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f
    }()
}
