import SwiftUI

struct RadialTrackerView: View {
    let habits: [Habit]
    let month: Date

    private let cal = Calendar.current

    private var daysInMonth: Int {
        cal.range(of: .day, in: .month, for: month)?.count ?? 30
    }
    private var ringCount: Int { min(habits.count, 10) }

    var body: some View {
        GeometryReader { geo in
            let size   = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let outerR = size * 0.44
            let innerR = size * 0.18
            let ringW  = ringCount > 0 ? (outerR - innerR) / CGFloat(max(ringCount, 1)) : 0
            let startAngle: Double = -90

            ZStack {
                // Day numbers
                ForEach(1...max(daysInMonth, 1), id: \.self) { day in
                    let angle  = Angle.degrees(startAngle + (360.0 / Double(daysInMonth)) * Double(day - 1))
                    let labelR = outerR + 14
                    let pos    = CGPoint(
                        x: center.x + CGFloat(cos(angle.radians)) * labelR,
                        y: center.y + CGFloat(sin(angle.radians)) * labelR
                    )
                    Text("\(day)")
                        .font(.system(size: 7.5, weight: .regular))
                        .foregroundStyle(Color.ink.opacity(0.35))
                        .position(pos)
                }

                // Rings — outermost = habit[0]
                ForEach(0..<ringCount, id: \.self) { ringIdx in
                    let habit  = habits[ringIdx]
                    let rOuter = outerR - CGFloat(ringIdx) * ringW
                    let rInner = rOuter - ringW + 1.5

                    ForEach(1...max(daysInMonth, 1), id: \.self) { day in
                        let date    = dateFor(day: day)
                        let isFuture = date > Calendar.current.startOfDay(for: .now)
                        let done    = habit.isCompleted(on: date)

                        ArcCell(
                            day: day,
                            totalDays: daysInMonth,
                            innerR: rInner,
                            outerR: rOuter,
                            startAngle: startAngle,
                            filled: done,
                            isFuture: isFuture,
                            isPositive: habit.isPositive,
                            center: center
                        )
                    }
                }

                // Center hole
                Circle()
                    .fill(Color.ivory)
                    .frame(width: innerR * 2 - 4, height: innerR * 2 - 4)
                    .position(center)

                // Habit-count label in center
                Text("\(store_ringCount())")
                    .font(.serif(.caption2))
                    .foregroundStyle(Color.ink.opacity(0.3))
                    .position(center)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func dateFor(day: Int) -> Date {
        cal.date(bySetting: .day, value: day, of: month) ?? month
    }

    private func store_ringCount() -> String {
        ringCount > 0 ? "\(ringCount)" : ""
    }
}

// MARK: - Arc segment
struct ArcCell: View {
    let day: Int
    let totalDays: Int
    let innerR: CGFloat
    let outerR: CGFloat
    let startAngle: Double
    let filled: Bool
    let isFuture: Bool
    let isPositive: Bool
    let center: CGPoint

    private var sliceDeg: Double { 360.0 / Double(totalDays) }
    private var startDeg: Double { startAngle + sliceDeg * Double(day - 1) }
    private var endDeg:   Double { startDeg + sliceDeg - 0.6 }

    private var fillColor: Color {
        if isFuture  { return Color.sand.opacity(0.4) }
        if filled    { return isPositive ? Color.sage : Color.clay }
        return Color.sand
    }

    var body: some View {
        Path { p in
            p.addArc(center: center, radius: outerR,
                     startAngle: .degrees(startDeg), endAngle: .degrees(endDeg), clockwise: false)
            p.addArc(center: center, radius: innerR,
                     startAngle: .degrees(endDeg),   endAngle: .degrees(startDeg), clockwise: true)
            p.closeSubpath()
        }
        .fill(fillColor)
    }
}
