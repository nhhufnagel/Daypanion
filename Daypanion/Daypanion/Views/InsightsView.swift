import SwiftUI
import Charts

// MARK: - Data models
private struct WeekPoint: Identifiable {
    let id = UUID()
    let label: String   // "W20"
    let rate: Double    // 0.0 – 1.0
}

private struct HabitStat: Identifiable {
    let id: UUID
    let name: String
    let isPositive: Bool
    let rate30: Double
    let currentStreak: Int
    let bestStreak: Int
    let doneThisMonth: Int
    let daysThisMonth: Int
}

// MARK: - View
struct InsightsView: View {
    @EnvironmentObject var store:    HabitStore
    @EnvironmentObject var appState: AppState

    private let cal = Calendar.current

    // MARK: Computed metrics
    private var daysLogged: Int {
        var dates = Set<String>()
        for h in store.positive {
            for (key, val) in h.completions where val { dates.insert(key) }
        }
        return dates.count
    }

    private var bestCurrentStreak: Int {
        store.habits.map { $0.currentStreak() }.max() ?? 0
    }

    private var thisMonthRate: Double {
        let positives = store.positive
        guard !positives.isEmpty else { return 0 }
        let today    = cal.component(.day, from: .now)
        var total = 0, done = 0
        for day in 1...today {
            guard let date = cal.date(bySetting: .day, value: day, of: .now) else { continue }
            for h in positives { total += 1; if h.isCompleted(on: date) { done += 1 } }
        }
        return total > 0 ? Double(done) / Double(total) : 0
    }

    private var weeklyTrend: [WeekPoint] {
        let positives = store.positive
        guard !positives.isEmpty else { return [] }
        return (0..<8).reversed().compactMap { offset -> WeekPoint? in
            guard let ref = cal.date(byAdding: .weekOfYear, value: -offset, to: .now) else { return nil }
            let dates = cal.isoWeekDates(for: ref).filter { $0 <= .now }
            guard !dates.isEmpty else { return nil }
            let total = positives.count * dates.count
            let done  = positives.reduce(0) { s, h in s + dates.filter { h.isCompleted(on: $0) }.count }
            return WeekPoint(label: "W\(cal.isoWeekNumber(for: ref))",
                             rate: total > 0 ? Double(done) / Double(total) : 0)
        }
    }

    private var habitStats: [HabitStat] {
        let today     = cal.component(.day, from: .now)
        let daysIn    = today
        return store.habits.map { h in
            var done = 0
            for day in 1...max(daysIn, 1) {
                if let d = cal.date(bySetting: .day, value: day, of: .now),
                   h.isCompleted(on: d) { done += 1 }
            }
            return HabitStat(
                id:             h.id,
                name:           h.name,
                isPositive:     h.isPositive,
                rate30:         h.completionRate(days: 30),
                currentStreak:  h.currentStreak(),
                bestStreak:     h.bestStreak(),
                doneThisMonth:  done,
                daysThisMonth:  daysIn
            )
        }
    }

    private var bestHabit: HabitStat? {
        habitStats.filter { $0.isPositive && $0.doneThisMonth > 0 }
                  .max(by: { $0.rate30 < $1.rate30 })
    }
    private var needsAttention: HabitStat? {
        habitStats.filter { $0.isPositive && $0.doneThisMonth >= 0 }
                  .min(by: { $0.rate30 < $1.rate30 })
    }

    // MARK: Body
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // Visual header
                    Text("Insights")
                        .font(.serif(.largeTitle)).fontWeight(.regular).foregroundStyle(Color.ink)
                        .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 24)

                    if store.habits.isEmpty {
                        emptyState
                    } else {
                        // ── Top stat tiles ──────────────────────────────────
                        HStack(spacing: 10) {
                            InsightTile(label: "DAYS LOGGED",  value: "\(daysLogged)",
                                        sub: "total",          color: Color.sage)
                            InsightTile(label: "BEST STREAK",  value: "\(bestCurrentStreak)d",
                                        sub: "any habit",      color: Color.sage)
                            InsightTile(label: "THIS MONTH",   value: "\(Int(thisMonthRate * 100))%",
                                        sub: "completion",     color: thisMonthRate >= 0.7 ? Color.sage : Color.clay)
                        }
                        .padding(.horizontal, 16).padding(.bottom, 28)

                        // ── Weekly trend chart ───────────────────────────────
                        if !weeklyTrend.isEmpty {
                            insightSectionHeader("WEEKLY TREND")
                            Chart(weeklyTrend) { point in
                                BarMark(
                                    x: .value("Week", point.label),
                                    y: .value("Rate", point.rate)
                                )
                                .foregroundStyle(
                                    point.rate >= 0.7 ? Color.sage : Color.clay
                                )
                                .cornerRadius(4)
                            }
                            .chartYAxis {
                                AxisMarks(values: [0, 0.5, 1.0]) { val in
                                    AxisGridLine(stroke: StrokeStyle(dash: [3]))
                                        .foregroundStyle(Color.sand)
                                    AxisValueLabel {
                                        if let d = val.as(Double.self) {
                                            Text("\(Int(d * 100))%")
                                                .font(.system(size: 9))
                                                .foregroundStyle(Color.ink.opacity(0.4))
                                        }
                                    }
                                }
                            }
                            .chartXAxis {
                                AxisMarks { val in
                                    AxisValueLabel()
                                        .font(.system(size: 9))
                                        .foregroundStyle(Color.ink.opacity(0.4))
                                }
                            }
                            .frame(height: 140)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 28)
                        }

                        // ── Highlights ───────────────────────────────────────
                        if bestHabit != nil || needsAttention != nil {
                            insightSectionHeader("HIGHLIGHTS")
                            HStack(spacing: 10) {
                                if let b = bestHabit {
                                    HighlightCard(title: "LEADING", habitName: b.name,
                                                  value: "\(Int(b.rate30 * 100))%", color: Color.sage)
                                }
                                if let n = needsAttention, n.id != bestHabit?.id {
                                    HighlightCard(title: "NEEDS LOVE", habitName: n.name,
                                                  value: "\(Int(n.rate30 * 100))%", color: Color.clay)
                                }
                            }
                            .padding(.horizontal, 16).padding(.bottom, 28)
                        }

                        // ── Habit breakdown ──────────────────────────────────
                        insightSectionHeader("HABIT BREAKDOWN")
                        VStack(spacing: 0) {
                            ForEach(habitStats) { stat in
                                HabitBreakdownRow(stat: stat)
                                if stat.id != habitStats.last?.id {
                                    Divider().padding(.leading, 20)
                                }
                            }
                        }
                        .background(Color.sand.opacity(0.5))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal, 16)
                        .padding(.bottom, 28)

                        // ── Streak table ─────────────────────────────────────
                        insightSectionHeader("STREAKS")
                        VStack(spacing: 0) {
                            streakHeader
                            ForEach(habitStats.sorted { $0.currentStreak > $1.currentStreak }) { stat in
                                StreakRow(stat: stat)
                                if stat.id != habitStats.last?.id {
                                    Divider().padding(.leading, 20)
                                }
                            }
                        }
                        .background(Color.sand.opacity(0.5))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal, 16)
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

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 36)).foregroundStyle(Color.ink.opacity(0.2))
            Text("Add habits to see insights")
                .font(.system(size: 14)).foregroundStyle(Color.ink.opacity(0.35))
        }
        .frame(maxWidth: .infinity).padding(.top, 60)
    }

    private func insightSectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold)).tracking(2.5)
            .foregroundStyle(Color.ink.opacity(0.4))
            .padding(.horizontal, 20).padding(.bottom, 8)
    }

    private var streakHeader: some View {
        HStack {
            Text("Habit").frame(maxWidth: .infinity, alignment: .leading)
            Text("Now").frame(width: 48, alignment: .center)
            Text("Best").frame(width: 48, alignment: .center)
        }
        .font(.system(size: 10, weight: .semibold)).tracking(1.5)
        .foregroundStyle(Color.ink.opacity(0.4))
        .padding(.horizontal, 20).padding(.vertical, 10)
    }
}

// MARK: - Sub-views

private struct InsightTile: View {
    let label: String
    let value: String
    let sub:   String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 9, weight: .semibold)).tracking(1.5)
                .foregroundStyle(Color.ink.opacity(0.4))
            Text(value)
                .font(.serif(.title)).fontWeight(.regular).foregroundStyle(color)
            Text(sub)
                .font(.system(size: 11)).foregroundStyle(Color.ink.opacity(0.4))
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.sand.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

private struct HighlightCard: View {
    let title:      String
    let habitName:  String
    let value:      String
    let color:      Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 9, weight: .semibold)).tracking(1.5)
                .foregroundStyle(color)
            Text(habitName)
                .font(.system(size: 14, weight: .medium)).foregroundStyle(Color.ink)
                .lineLimit(1)
            Text(value)
                .font(.serif(.title2)).fontWeight(.regular).foregroundStyle(color)
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(color.opacity(0.25), lineWidth: 1))
    }
}

private struct HabitBreakdownRow: View {
    let stat: HabitStat

    private var barColor: Color { stat.isPositive ? Color.sage : Color.clay }
    private var fraction: Double { min(max(stat.rate30, 0), 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(stat.name).font(.system(size: 14)).foregroundStyle(Color.ink).lineLimit(1)
                Spacer()
                Text(stat.isPositive
                     ? "\(stat.doneThisMonth)/\(stat.daysThisMonth)"
                     : "\(stat.doneThisMonth) occ.")
                    .font(.system(size: 12)).foregroundStyle(Color.ink.opacity(0.4))
                Text("\(Int(stat.rate30 * 100))%")
                    .font(.system(size: 12, weight: .semibold)).foregroundStyle(barColor)
                    .frame(width: 36, alignment: .trailing)
            }
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3).fill(Color.sand).frame(height: 5)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(barColor)
                        .frame(width: geo.size.width * fraction, height: 5)
                }
            }
            .frame(height: 5)
        }
        .padding(.horizontal, 20).padding(.vertical, 12)
    }
}

private struct StreakRow: View {
    let stat: HabitStat

    var body: some View {
        HStack {
            Circle()
                .fill(stat.isPositive ? Color.sage : Color.clay)
                .frame(width: 7, height: 7)
            Text(stat.name).font(.system(size: 14)).foregroundStyle(Color.ink)
                .lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)
            Text(stat.currentStreak > 0 ? "\(stat.currentStreak)d" : "–")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(stat.currentStreak > 0 ? Color.sage : Color.ink.opacity(0.3))
                .frame(width: 48, alignment: .center)
            Text(stat.bestStreak > 0 ? "\(stat.bestStreak)d" : "–")
                .font(.system(size: 14)).foregroundStyle(Color.ink.opacity(0.5))
                .frame(width: 48, alignment: .center)
        }
        .padding(.horizontal, 20).padding(.vertical, 10)
    }
}
