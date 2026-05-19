import SwiftUI

struct WatchTodayView: View {
    @EnvironmentObject var store: WatchStore

    private var dayName: String {
        let f = DateFormatter(); f.dateFormat = "EEEE"; return f.string(from: .now)
    }
    private var dateStr: String {
        let f = DateFormatter(); f.dateFormat = "MMM d"; return f.string(from: .now)
    }
    private var doneCount: Int  { store.positive.filter { $0.isDoneToday }.count }
    private var totalDo: Int    { store.positive.count }

    var body: some View {
        if store.habits.isEmpty {
            emptyState
        } else {
            habitList
        }
    }

    private var habitList: some View {
        List {
            // Header
            VStack(alignment: .leading, spacing: 2) {
                Text(dayName)
                    .font(.system(.headline, design: .serif))
                    .foregroundStyle(.primary)
                HStack(spacing: 4) {
                    Text(dateStr)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                    Spacer()
                    if totalDo > 0 {
                        Text("\(doneCount)/\(totalDo)")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))

            // DO habits
            if !store.positive.isEmpty {
                Section("DO") {
                    ForEach(store.positive) { habit in
                        WatchHabitRow(habit: habit)
                            .environmentObject(store)
                    }
                }
            }

            // AVOID habits
            if !store.negative.isEmpty {
                Section("AVOID") {
                    ForEach(store.negative) { habit in
                        WatchHabitRow(habit: habit)
                            .environmentObject(store)
                    }
                }
            }
        }
        .listStyle(.carousel)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "iphone.and.arrow.forward")
                .font(.system(size: 28))
                .foregroundStyle(.secondary)
            Text("Open Daypanion on your iPhone to set up habits.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

// MARK: - Habit row
struct WatchHabitRow: View {
    @EnvironmentObject var store: WatchStore
    let habit: WatchHabit

    // Sage ≈ green for watch, clay ≈ terracotta
    private var accentColor: Color { habit.isPositive ? Color(red: 0.42, green: 0.55, blue: 0.40) : Color(red: 0.72, green: 0.50, blue: 0.43) }

    var body: some View {
        Button {
            store.toggle(habit)
        } label: {
            HStack(spacing: 10) {
                // Checkbox
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(habit.isDoneToday ? accentColor : Color.gray.opacity(0.25))
                        .frame(width: 24, height: 24)
                    if habit.isDoneToday {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }

                Text(habit.name)
                    .font(.system(size: 14))
                    .foregroundStyle(habit.isDoneToday ? .secondary : .primary)
                    .strikethrough(habit.isDoneToday && habit.isPositive)

                Spacer()

                // Status dot
                Circle()
                    .fill(habit.isDoneToday ? accentColor : Color.gray.opacity(0.3))
                    .frame(width: 7, height: 7)
            }
        }
        .buttonStyle(.plain)
        .listRowBackground(
            RoundedRectangle(cornerRadius: 10)
                .fill(habit.isDoneToday ? accentColor.opacity(0.12) : Color.gray.opacity(0.08))
        )
    }
}
