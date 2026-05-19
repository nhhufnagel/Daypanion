import SwiftUI

struct MonthView: View {
    @EnvironmentObject var store:    HabitStore
    @EnvironmentObject var appState: AppState
    @State private var selectedMonth: Date = Calendar.current.startOfMonth(for: .now)
    private let cal = Calendar.current

    private var monthTitle: String {
        let f = DateFormatter(); f.dateFormat = "MMMM yyyy"; return f.string(from: selectedMonth)
    }
    private var canGoForward: Bool {
        !cal.isDate(selectedMonth, equalTo: cal.startOfMonth(for: .now), toGranularity: .month)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Visual header
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(monthTitle)
                            .font(.serif(.title2)).fontWeight(.regular).foregroundStyle(Color.ink)
                    }
                    Spacer()
                    HStack(spacing: 20) {
                        Button { stepMonth(-1) } label: {
                            Image(systemName: "chevron.left").font(.system(size: 14, weight: .medium))
                        }
                        Button { stepMonth(1) } label: {
                            Image(systemName: "chevron.right").font(.system(size: 14, weight: .medium))
                        }
                        .disabled(!canGoForward).opacity(canGoForward ? 1 : 0.25)
                    }
                    .foregroundStyle(Color.ink)
                }
                .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 12)

                if store.habits.isEmpty {
                    Spacer()
                    Text("Add habits to see your month")
                        .font(.system(size: 14)).foregroundStyle(Color.ink.opacity(0.3))
                    Spacer()
                } else {
                    RadialTrackerView(habits: store.habits, month: selectedMonth)
                        .frame(maxWidth: .infinity).padding(.horizontal, 8).padding(.bottom, 90)
                }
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

    private func stepMonth(_ d: Int) {
        if let next = cal.date(byAdding: .month, value: d, to: selectedMonth) { selectedMonth = next }
    }
}
