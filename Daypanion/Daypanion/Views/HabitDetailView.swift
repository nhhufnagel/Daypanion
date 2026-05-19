import SwiftUI

struct HabitDetailView: View {
    @EnvironmentObject var store: HabitStore
    let habit: Habit

    // Live version from store so stats update after toggles
    private var live: Habit { store.habits.first(where: { $0.id == habit.id }) ?? habit }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Meta label
                Text(live.isPositive ? "POSITIVE HABIT" : "NEGATIVE HABIT")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(2.5)
                    .foregroundStyle(live.isPositive ? Color.sage : Color.clay)
                    .padding(.top, 24)
                    .padding(.horizontal, 20)

                Text(live.name)
                    .font(.serif(.largeTitle))
                    .fontWeight(.regular)
                    .foregroundStyle(Color.ink)
                    .padding(.top, 4)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)

                Divider().padding(.horizontal, 20)

                // Stat tiles
                HStack(spacing: 10) {
                    StatTile(label: "CURRENT", value: "\(live.currentStreak())d",
                             sub: "streak", solid: true,
                             color: live.isPositive ? .sage : .clay)
                    StatTile(label: "BEST", value: "\(live.bestStreak())d",
                             sub: "longest", solid: false,
                             color: live.isPositive ? .sage : .clay)
                    StatTile(label: "RATE", value: "\(Int(live.completionRate(days: 30) * 100))%",
                             sub: "last 30", solid: false,
                             color: live.isPositive ? .sage : .clay)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                // Recent activity (28 days in two 14-day rows)
                VStack(alignment: .leading, spacing: 10) {
                    Text("RECENT")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(2.5)
                        .foregroundStyle(Color.ink.opacity(0.4))

                    ActivityGrid(habit: live)
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)

                // Notes
                NotesSection(habit: live)
                    .padding(.top, 24)
            }
            .padding(.bottom, 40)
        }
        .background(Color.ivory)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Stat tile
struct StatTile: View {
    let label: String
    let value: String
    let sub: String
    let solid: Bool
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 9, weight: .semibold))
                .tracking(1.5)
                .foregroundStyle(Color.ink.opacity(0.4))
            Text(value)
                .font(.serif(.title))
                .fontWeight(.regular)
                .foregroundStyle(solid ? color : Color.ink)
            Text(sub)
                .font(.system(size: 11))
                .foregroundStyle(Color.ink.opacity(0.4))
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(solid ? color.opacity(0.08) : Color.sand.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(white: 0.82), lineWidth: 0.8)
                        .opacity(solid ? 0 : 1)
                )
        )
    }
}

// MARK: - Activity grid (28 days, 2 rows × 14 cols)
struct ActivityGrid: View {
    let habit: Habit
    private let cal = Calendar.current
    private let cols = 14
    private let rows = 2

    private var days: [[Date]] {
        let total = cols * rows
        let allDays = (0..<total).compactMap {
            cal.date(byAdding: .day, value: -(total - 1 - $0), to: .now)
        }
        return stride(from: 0, to: allDays.count, by: cols).map {
            Array(allDays[$0..<min($0 + cols, allDays.count)])
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 4) {
                    ForEach(row, id: \.self) { date in
                        let done   = habit.isCompleted(on: date)
                        let isGood = habit.isPositive ? done : !done
                        RoundedRectangle(cornerRadius: 3)
                            .fill(done
                                ? (habit.isPositive ? Color.sage : Color.clay)
                                : Color.sand)
                            .frame(height: 18)
                            .overlay(
                                RoundedRectangle(cornerRadius: 3)
                                    .stroke(Color(white: 0.80), lineWidth: 0.5)
                                    .opacity(done ? 0 : 1)
                            )
                    }
                }
            }
            HStack {
                Text("4 weeks ago")
                Spacer()
                Text("today")
            }
            .font(.system(size: 10))
            .foregroundStyle(Color.ink.opacity(0.3))
        }
    }
}

// MARK: - Notes
struct NotesSection: View {
    @EnvironmentObject var store: HabitStore
    let habit: Habit

    private var recentNotes: [(date: Date, text: String)] {
        let fmt = DateFormatter(); fmt.dateFormat = "yyyy-MM-dd"
        let cal = Calendar.current
        return (0..<30).compactMap { i -> (Date, String)? in
            guard let d = cal.date(byAdding: .day, value: -i, to: .now) else { return nil }
            let key = Habit.dateKey(d)
            guard let txt = habit.notes[key], !txt.isEmpty else { return nil }
            return (d, txt)
        }
    }

    private func dayLabel(_ date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "EEE"
        return f.string(from: date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("NOTES")
                .font(.system(size: 10, weight: .semibold))
                .tracking(2.5)
                .foregroundStyle(Color.ink.opacity(0.4))
                .padding(.horizontal, 20)

            if recentNotes.isEmpty {
                Text("No notes yet")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.ink.opacity(0.25))
                    .padding(.horizontal, 20)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(recentNotes, id: \.date) { item in
                        HStack(alignment: .top, spacing: 8) {
                            Text(dayLabel(item.date) + " ·")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Color.ink.opacity(0.4))
                                .frame(width: 40, alignment: .leading)
                            Text(item.text)
                                .font(.system(size: 13))
                                .foregroundStyle(Color.ink.opacity(0.8))
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        if item.date != recentNotes.last?.date {
                            Divider().padding(.leading, 56)
                        }
                    }
                }
                .background(Color.sand.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(.horizontal, 20)
            }

            // Add note for today
            NoteInput(habit: habit)
                .padding(.horizontal, 20)
        }
    }
}

struct NoteInput: View {
    @EnvironmentObject var store: HabitStore
    let habit: Habit
    @State private var text: String = ""

    private var todayKey: String { Habit.dateKey(.now) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Today's note")
                .font(.system(size: 10, weight: .semibold))
                .tracking(1.5)
                .foregroundStyle(Color.ink.opacity(0.35))
            TextField("Add a note…", text: $text)
                .font(.system(size: 14))
                .foregroundStyle(Color.ink)
                .padding(10)
                .background(Color.sand.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .onSubmit { store.setNote(text, for: habit, on: .now) }
                .onChange(of: text) { _, v in store.setNote(v, for: habit, on: .now) }
        }
        .onAppear { text = habit.note(on: .now) }
    }
}
