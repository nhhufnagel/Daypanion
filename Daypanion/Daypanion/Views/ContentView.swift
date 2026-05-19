import SwiftUI

enum AppTab { case today, week, month, insights, profile }

struct ContentView: View {
    @EnvironmentObject var store:    HabitStore
    @EnvironmentObject var appState: AppState
    @State private var tab: AppTab = .today

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.ivory.ignoresSafeArea()

            Group {
                switch tab {
                case .today:    TodayView()
                case .week:     WeekView()
                case .month:    MonthView()
                case .insights: InsightsView()
                case .profile:  MeView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            AppTabBar(selected: $tab)
        }
        .sheet(isPresented: $appState.showAddHabit) {
            AddHabitView().environmentObject(store)
        }
    }
}

// MARK: - Tab Bar (5 items, glass pill, no centre +)
struct AppTabBar: View {
    @Binding var selected: AppTab

    private let items: [(label: String, icon: String, tab: AppTab)] = [
        ("Day",      "sun.max",                    .today),
        ("Week",     "calendar",                   .week),
        ("Month",    "circle.grid.3x3",            .month),
        ("Insights", "chart.line.uptrend.xyaxis",  .insights),
        ("Profile",  "person",                     .profile),
    ]

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            ForEach(items, id: \.tab.hashValue) { item in
                TabPill(label: item.label, icon: item.icon,
                        tab: item.tab, selected: $selected)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background {
            Capsule().glassEffect(.regular, in: .capsule)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }
}

private struct TabPill: View {
    let label: String
    let icon: String
    let tab: AppTab
    @Binding var selected: AppTab

    var isOn: Bool { selected == tab }

    var body: some View {
        Button { selected = tab } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: isOn ? .semibold : .regular))
                Text(label)
                    .font(.system(size: 9, weight: .medium))
                    .opacity(isOn ? 1 : 0.45)
            }
            .foregroundStyle(isOn ? Color.ink : Color.ink.opacity(0.4))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .animation(.easeInOut(duration: 0.15), value: isOn)
        }
        .buttonStyle(.plain)
    }
}

// Make AppTab hashable for ForEach
extension AppTab: Hashable {}
