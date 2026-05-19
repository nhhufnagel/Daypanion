import SwiftUI

// MARK: - Adaptive Palette (light + dark)
extension Color {
    // Backgrounds
    static let ivory = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor(red: 0.110, green: 0.102, blue: 0.090, alpha: 1)   // #1C1A17
            : UIColor(red: 0.961, green: 0.949, blue: 0.922, alpha: 1)   // #F5F2EB
    })
    static let sand = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor(red: 0.175, green: 0.161, blue: 0.141, alpha: 1)   // #2C2924
            : UIColor(red: 0.918, green: 0.894, blue: 0.851, alpha: 1)   // #EAE4D9
    })

    // Accent — same hue, slightly brighter in dark so they pop against a dark bg
    static let sage = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor(red: 0.510, green: 0.675, blue: 0.482, alpha: 1)   // brighter sage
            : UIColor(red: 0.420, green: 0.549, blue: 0.396, alpha: 1)   // #6B8C65
    })
    static let clay = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor(red: 0.800, green: 0.576, blue: 0.510, alpha: 1)   // brighter clay
            : UIColor(red: 0.718, green: 0.498, blue: 0.431, alpha: 1)   // #B87F6E
    })

    // Text / chrome
    static let ink = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor(red: 0.941, green: 0.929, blue: 0.898, alpha: 1)   // #F0EDE5 warm white
            : UIColor(red: 0.145, green: 0.137, blue: 0.125, alpha: 1)   // #252320
    })
}

// MARK: - Typography
extension Font {
    static func serif(_ style: Font.TextStyle) -> Font {
        .system(style, design: .serif)
    }
}

// MARK: - Shared UI atoms
struct DashedDividerLabel: View {
    let text: String
    var color: Color = .clay

    var body: some View {
        HStack(spacing: 10) {
            Text(text)
                .font(.system(size: 10, weight: .semibold))
                .tracking(2.5)
                .foregroundStyle(color)
            Rectangle()
                .fill(color.opacity(0.35))
                .frame(height: 0.6)
        }
        .padding(.horizontal, 20)
    }
}

struct HabitCheckbox: View {
    let checked: Bool
    let isPositive: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(checked ? (isPositive ? Color.sage : Color.clay) : Color.sand)
            RoundedRectangle(cornerRadius: 4)
                .stroke(checked ? Color.clear : Color(white: 0.65).opacity(0.6), lineWidth: 1)
            if checked {
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: 26, height: 26)
    }
}

// MARK: - Toolbar + button (shared across all tabs)
struct PlusToolbarButton: View {
    @EnvironmentObject var appState: AppState
    var body: some View {
        Button { appState.showAddHabit = true } label: {
            Image(systemName: "plus")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color.ink)
        }
    }
}
