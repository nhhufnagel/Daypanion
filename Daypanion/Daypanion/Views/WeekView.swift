import SwiftUI

struct WeekView: View {
    @EnvironmentObject var store:    HabitStore
    @EnvironmentObject var appState: AppState
    @State private var referenceDate: Date = .now
    private let cal = Calendar.current
    private let dayLetters = ["M", "T", "W", "T", "F", "S", "S"]

    private var weekDates: [Date] { cal.isoWeekDates(for: referenceDate) }
    private var weekNum:   Int    { cal.isoWeekNumber(for: referenceDate) }
    private var canGoForward: Bool {
        !cal.isDate(referenceDate, equalTo: .now, toGranularity: .weekOfYear)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Visual header
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(cal.weekRangeString(for: referenceDate))
                                .font(.serif(.title2)).fontWeight(.regular).foregroundStyle(Color.ink)
                            Text("Week \(weekNum)")
                                .font(.system(size: 13)).foregroundStyle(Color.ink.opacity(0.4))
                        }
                        Spacer()
                        HStack(spacing: 20) {
                            Button { stepWeek(-1) } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 14, weight: .medium))
                            }
                            Button { stepWeek(1) } label: {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .medium))
                            }
                            .disabled(!canGoForward).opacity(canGoForward ? 1 : 0.25)
                        }
                        .foregroundStyle(Color.ink)
                    }
                    .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 16)

                    // Day column headers
                    HStack(spacing: 0) {
                        Text("").frame(width: 100, alignment: .leading)
                        ForEach(Array(zip(dayLetters, weekDates)), id: \.1) { letter, date in
                            Text(letter)
                                .font(.system(size: 11, weight: .semibold)).tracking(0.5)
                                .foregroundStyle(date.isToday ? Color.ink : Color.ink.opacity(0.4))
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 20).padding(.bottom, 10)

                    Divider().foregroundStyle(Color.sand).padding(.horizontal, 20)

                    if store.habits.isEmpty {
                        Text("No habits yet — tap + to add one")
                            .font(.system(size: 13)).foregroundStyle(Color.ink.opacity(0.3))
                            .frame(maxWidth: .infinity).padding(.top, 48)
                    } else {
                        if !store.positive.isEmpty {
                            DashedDividerLabel(text: "POSITIVE", color: Color.sage).padding(.top, 14)
                            ForEach(store.positive) { habit in
                                NavigationLink(destination: HabitDetailView(habit: habit)) {
                                    WeekRow(habit: habit, dates: weekDates)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        if !store.negative.isEmpty {
                            DashedDividerLabel(text: "NEGATIVE", color: Color.clay).padding(.top, 14)
                            ForEach(store.negative) { habit in
                                NavigationLink(destination: HabitDetailView(habit: habit)) {
                                    WeekRow(habit: habit, dates: weekDates)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.bottom, 90)
            }
            .background(Color.ivory)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.ivory, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { PlusToolbarButton() }
            }
        }
    }

    private func stepWeek(_ d: Int) {
        if let next = cal.date(byAdding: .weekOfYear, value: d, to: referenceDate) {
            referenceDate = next
        }
    }
}

struct WeekRow: View {
    @EnvironmentObject var store: HabitStore
    let habit: Habit
    let dates: [Date]

    var body: some View {
        HStack(spacing: 0) {
            Text(habit.name)
                .font(.system(size: 14)).foregroundStyle(Color.ink.opacity(0.85))
                .lineLimit(1).frame(width: 100, alignment: .leading).padding(.leading, 20)
            ForEach(dates, id: \.self) { date in
                Button {
                    if !date.isFuture { store.toggle(habit: habit, on: date) }
                } label: {
                    let filled = habit.isCompleted(on: date)
                    Circle()
                        .fill(filled && !date.isFuture
                              ? (habit.isPositive ? Color.sage : Color.clay)
                              : Color.clear)
                        .frame(width: 20, height: 20)
                        .overlay(Circle().stroke(
                            date.isFuture ? Color.sand : (filled ? Color.clear : Color.sand),
                            lineWidth: 1.2))
                }
                .buttonStyle(.plain).frame(maxWidth: .infinity)
            }
        }
        .frame(minHeight: 40).contentShape(Rectangle())
    }
}
