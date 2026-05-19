import Foundation

class HabitStore: ObservableObject {
    // Singleton so WatchSessionManager can call it without a reference
    static let shared = HabitStore()

    @Published var habits: [Habit] = [] {
        didSet {
            save()
            // syncHabits is @MainActor — dispatch so didSet (nonisolated) can call it
            Task { @MainActor in
                WatchSessionManager.shared.syncHabits(self.habits)
            }
        }
    }

    var positive: [Habit] { habits.filter { $0.isPositive } }
    var negative: [Habit] { habits.filter { !$0.isPositive } }

    private let key = "daypanion.habits.v2"
    // App Group shared with Watch + Widget extensions
    private let defaults = UserDefaults(suiteName: "group.com.daypanion.app") ?? .standard

    init() { load() }

    // MARK: - Mutations
    func toggle(habit: Habit, on date: Date) {
        guard let idx = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[idx].toggle(on: date)
    }

    // Called by WatchSessionManager when a toggle arrives from the watch
    func toggleById(_ id: UUID, dateKey: String) {
        guard let idx = habits.firstIndex(where: { $0.id == id }) else { return }
        let current = habits[idx].completions[dateKey] ?? false
        habits[idx].completions[dateKey] = !current
    }

    func setNote(_ text: String, for habit: Habit, on date: Date) {
        guard let idx = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[idx].setNote(text, on: date)
    }

    func add(name: String, isPositive: Bool) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        habits.append(Habit(name: trimmed, isPositive: isPositive))
    }

    func delete(at offsets: IndexSet) {
        habits.remove(atOffsets: offsets)
    }

    func move(from source: IndexSet, to destination: Int) {
        habits.move(fromOffsets: source, toOffset: destination)
    }

    func update(habit: Habit, name: String) {
        guard let idx = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[idx].name = name.trimmingCharacters(in: .whitespaces)
    }

    // MARK: - Persistence (App Group UserDefaults)
    private func save() {
        if let data = try? JSONEncoder().encode(habits) {
            defaults.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([Habit].self, from: data)
        else { return }
        habits = decoded
    }
}
