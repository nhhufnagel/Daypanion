import SwiftUI

struct TodayView: View {
    @EnvironmentObject var store:    HabitStore
    @EnvironmentObject var appState: AppState
    @State private var dailyNote: String = ""
    @State private var showNote:  Bool   = false

    private let today = Date.now
    private let cal   = Calendar.current

    private var dayName:    String { formatted("EEEE") }
    private var dateString: String { formatted("MMM d") }
    private var doneCount:  Int    { store.positive.filter { $0.isCompleted(on: today) }.count }
    private var totalDo:    Int    { store.positive.count }
    private var noteKey:    String { "dailynote.\(Habit.dateKey(today))" }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Visual header
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(dayName)
                                .font(.serif(.largeTitle))
                                .fontWeight(.regular)
                                .foregroundStyle(Color.ink)
                            Text(dateString)
                                .font(.system(size: 13))
                                .foregroundStyle(Color.ink.opacity(0.45))
                        }
                        Spacer()
                        if totalDo > 0 {
                            HStack(spacing: 5) {
                                Image(systemName: "circle.lefthalf.filled")
                                    .font(.system(size: 13))
                                Text("\(doneCount) of \(totalDo)")
                                    .font(.system(size: 13))
                            }
                            .foregroundStyle(Color.ink.opacity(0.5))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)

                    if store.habits.isEmpty {
                        emptyState
                    } else {
                        if !store.positive.isEmpty {
                            DashedDividerLabel(text: "DO", color: Color.sage).padding(.bottom, 4)
                            ForEach(store.positive) { habit in
                                NavigationLink(destination: HabitDetailView(habit: habit)) {
                                    TodayRow(habit: habit, date: today)
                                }
                                .buttonStyle(.plain)
                                Divider().padding(.leading, 62).foregroundStyle(Color.sand)
                            }
                        }

                        if !store.negative.isEmpty {
                            DashedDividerLabel(text: "AVOID", color: Color.clay)
                                .padding(.top, 20).padding(.bottom, 4)
                            ForEach(store.negative) { habit in
                                NavigationLink(destination: HabitDetailView(habit: habit)) {
                                    TodayRow(habit: habit, date: today)
                                }
                                .buttonStyle(.plain)
                                Divider().padding(.leading, 62).foregroundStyle(Color.sand)
                            }
                        }
                    }

                    noteSection.padding(.top, 24)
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
        .onAppear { dailyNote = UserDefaults.standard.string(forKey: noteKey) ?? "" }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Text("No habits yet")
                .font(.serif(.body)).foregroundStyle(Color.ink.opacity(0.4))
            Text("Tap + to add your first")
                .font(.system(size: 13)).foregroundStyle(Color.ink.opacity(0.3))
        }
        .frame(maxWidth: .infinity).padding(.top, 60)
    }

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if showNote {
                TextEditor(text: $dailyNote)
                    .font(.system(size: 14)).foregroundStyle(Color.ink)
                    .frame(minHeight: 80).padding(.horizontal, 20)
                    .onChange(of: dailyNote) { _, v in
                        UserDefaults.standard.set(v, forKey: noteKey)
                    }
            } else {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { showNote = true }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus").font(.system(size: 11))
                        Text("note for today…").font(.system(size: 13).italic())
                    }
                    .foregroundStyle(Color.ink.opacity(0.35)).padding(.horizontal, 20)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func formatted(_ format: String) -> String {
        let f = DateFormatter(); f.dateFormat = format; return f.string(from: today)
    }
}

// MARK: - Row
struct TodayRow: View {
    @EnvironmentObject var store: HabitStore
    let habit: Habit
    let date:  Date

    private var done: Bool { habit.isCompleted(on: date) }
    private var statusLabel: String {
        habit.isPositive ? (done ? "done" : "–") : (done ? "logged" : "clean")
    }

    var body: some View {
        HStack(spacing: 16) {
            Button { store.toggle(habit: habit, on: date) } label: {
                HabitCheckbox(checked: done, isPositive: habit.isPositive)
            }
            .buttonStyle(.plain).padding(.leading, 20)

            Text(habit.name)
                .font(.system(size: 16))
                .foregroundStyle(Color.ink.opacity(done ? 0.4 : 0.9))
                .strikethrough(done && habit.isPositive, color: Color.ink.opacity(0.35))
                .lineLimit(1)

            Spacer()

            Text(statusLabel)
                .font(.system(size: 12)).foregroundStyle(Color.ink.opacity(0.35))
                .padding(.trailing, 20)
        }
        .frame(minHeight: 50).contentShape(Rectangle())
    }
}
