import SwiftUI

struct ManageHabitsView: View {
    @EnvironmentObject var store: HabitStore
    @State private var editMode: EditMode = .inactive
    @State private var showAdd = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.ivory.ignoresSafeArea()

            List {
                if !store.positive.isEmpty {
                    Section {
                        ForEach(store.positive) { habit in
                            HabitManageRow(habit: habit)
                        }
                        .onDelete { deleteFromSection($0, positive: true) }
                        .onMove(perform: store.move)
                    } header: {
                        sectionHeader("DO", color: Color.sage)
                    }
                }

                if !store.negative.isEmpty {
                    Section {
                        ForEach(store.negative) { habit in
                            HabitManageRow(habit: habit)
                        }
                        .onDelete { deleteFromSection($0, positive: false) }
                        .onMove(perform: store.move)
                    } header: {
                        sectionHeader("AVOID", color: Color.clay)
                    }
                }

                if store.habits.isEmpty {
                    Section {
                        Text("No habits yet — tap Add to get started.")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.ink.opacity(0.3))
                            .listRowBackground(Color.ivory)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color.ivory)
            .environment(\.editMode, $editMode)

            // Add habit button
            Button {
                showAdd = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text("Add habit")
                }
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color.ivory)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.ink)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .navigationTitle("Manage Habits")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(editMode == .active ? "Done" : "Edit") {
                    withAnimation { editMode = editMode == .active ? .inactive : .active }
                }
                .font(.system(size: 14))
                .foregroundStyle(Color.ink.opacity(0.6))
            }
        }
        .sheet(isPresented: $showAdd) {
            AddHabitView()
        }
    }

    private func sectionHeader(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .tracking(2.5)
            .foregroundStyle(color)
    }

    private func deleteFromSection(_ offsets: IndexSet, positive: Bool) {
        let section = store.habits.enumerated().filter { $0.element.isPositive == positive }.map(\.offset)
        store.delete(at: IndexSet(offsets.map { section[$0] }))
    }
}

private struct HabitManageRow: View {
    let habit: Habit
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(habit.isPositive ? Color.sage : Color.clay)
                .frame(width: 8, height: 8)
            Text(habit.name)
                .font(.system(size: 15))
                .foregroundStyle(Color.ink)
            Spacer()
            Text(habit.isPositive ? "do" : "avoid")
                .font(.system(size: 11))
                .foregroundStyle(Color.ink.opacity(0.3))
        }
        .listRowBackground(Color.ivory)
    }
}
