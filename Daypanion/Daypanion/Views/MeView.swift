import SwiftUI

enum SmallWidgetStyle: String, CaseIterable {
    case streak = "Streak"
    case ring   = "Ring"
    case next   = "Next"
}

enum MediumWidgetStyle: String, CaseIterable {
    case overview = "Overview"
    case weekGrid = "Week grid"
}

struct MeView: View {
    @EnvironmentObject var store:    HabitStore
    @EnvironmentObject var appState: AppState
    @StateObject private var notifMgr = NotificationManager.shared

    @AppStorage("widget.small",  store: UserDefaults(suiteName: "group.com.daypanion.app"))
    private var smallWidget: String = SmallWidgetStyle.streak.rawValue

    @AppStorage("widget.medium", store: UserDefaults(suiteName: "group.com.daypanion.app"))
    private var mediumWidget: String = MediumWidgetStyle.overview.rawValue

    @State private var showingManageHabits = false
    @State private var notifEnabled: Bool  = false
    @State private var reminderTime: Date  = Date()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Visual header
                    Text("Profile")
                        .font(.serif(.largeTitle)).fontWeight(.regular).foregroundStyle(Color.ink)
                        .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 28)

                    // NOTIFICATIONS
                    SettingsSectionHeader(title: "NOTIFICATIONS")
                    SettingsCard {
                        Toggle(isOn: $notifEnabled) {
                            SettingsRow(icon: "bell", label: "Daily reminder")
                        }
                        .tint(Color.sage)
                        .onChange(of: notifEnabled) { _, enabled in
                            notifMgr.isEnabled = enabled
                            Task {
                                if enabled {
                                    let ok = await notifMgr.requestPermission()
                                    if ok { notifMgr.schedule(habitNames: store.habits.map(\.name)) }
                                    else  { notifEnabled = false; notifMgr.isEnabled = false }
                                } else { notifMgr.cancel() }
                            }
                        }
                        if notifEnabled {
                            Divider().padding(.leading, 44)
                            DatePicker(selection: $reminderTime, displayedComponents: .hourAndMinute) {
                                SettingsRow(icon: "clock", label: "Time")
                            }
                            .datePickerStyle(.compact).tint(Color.sage)
                            .onChange(of: reminderTime) { _, t in
                                notifMgr.reminderTime = t
                                notifMgr.schedule(habitNames: store.habits.map(\.name))
                            }
                        }
                    }
                    if notifEnabled && !notifMgr.isAuthorized {
                        Text("Notifications blocked in System Settings.")
                            .font(.system(size: 12)).foregroundStyle(Color.clay)
                            .padding(.horizontal, 20).padding(.top, 6)
                    }

                    // WIDGETS
                    SettingsSectionHeader(title: "WIDGETS")
                    SettingsCard {
                        VStack(alignment: .leading, spacing: 0) {
                            SettingsRow(icon: "square", label: "Small widget")
                            Picker("Small", selection: $smallWidget) {
                                ForEach(SmallWidgetStyle.allCases, id: \.rawValue) {
                                    Text($0.rawValue).tag($0.rawValue)
                                }
                            }
                            .pickerStyle(.segmented).padding(.leading, 44).padding(.bottom, 4)
                        }
                        Divider().padding(.leading, 44)
                        VStack(alignment: .leading, spacing: 0) {
                            SettingsRow(icon: "rectangle", label: "Medium widget")
                            Picker("Medium", selection: $mediumWidget) {
                                ForEach(MediumWidgetStyle.allCases, id: \.rawValue) {
                                    Text($0.rawValue).tag($0.rawValue)
                                }
                            }
                            .pickerStyle(.segmented).padding(.leading, 44).padding(.bottom, 4)
                        }
                    }

                    // HABITS
                    SettingsSectionHeader(title: "HABITS")
                    SettingsCard {
                        Button { showingManageHabits = true } label: {
                            HStack {
                                SettingsRow(icon: "list.bullet", label: "Manage habits")
                                Spacer()
                                Text("\(store.habits.count)")
                                    .font(.system(size: 13)).foregroundStyle(Color.ink.opacity(0.35))
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(Color.ink.opacity(0.3)).padding(.trailing, 4)
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    // APPLE WATCH
                    SettingsSectionHeader(title: "APPLE WATCH")
                    SettingsCard {
                        SettingsRow(icon: "applewatch", label: "Sync to Watch")
                        Divider().padding(.leading, 44)
                        HStack {
                            SettingsRow(icon: "checkmark.circle", label: "Watch status")
                            Spacer()
                            WatchStatusBadge().padding(.trailing, 4)
                        }
                    }

                    // ABOUT
                    SettingsSectionHeader(title: "ABOUT")
                    SettingsCard {
                        HStack {
                            SettingsRow(icon: "info.circle", label: "Version")
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                                .font(.system(size: 13)).foregroundStyle(Color.ink.opacity(0.35))
                                .padding(.trailing, 4)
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
            .navigationDestination(isPresented: $showingManageHabits) {
                ManageHabitsView()
            }
        }
        .task {
            await notifMgr.checkAuthorizationStatus()
            notifEnabled  = notifMgr.isEnabled
            reminderTime  = notifMgr.reminderTime
        }
    }
}

// MARK: - Setting atoms
struct SettingsSectionHeader: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.system(size: 10, weight: .semibold)).tracking(2.5)
            .foregroundStyle(Color.ink.opacity(0.4))
            .padding(.horizontal, 20).padding(.top, 22).padding(.bottom, 6)
    }
}

struct SettingsCard<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .background(Color.sand.opacity(0.55))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 16)
    }
}

struct SettingsRow: View {
    let icon: String
    let label: String
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 15))
                .frame(width: 22).foregroundStyle(Color.ink.opacity(0.5)).padding(.leading, 12)
            Text(label).font(.system(size: 15)).foregroundStyle(Color.ink)
        }
        .frame(minHeight: 46)
    }
}

struct WatchStatusBadge: View {
    @State private var isReachable = false
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(isReachable ? Color.sage : Color.ink.opacity(0.2)).frame(width: 7, height: 7)
            Text(isReachable ? "Connected" : "Not paired")
                .font(.system(size: 12)).foregroundStyle(Color.ink.opacity(0.4))
        }
        .onAppear { isReachable = WatchSessionManager.shared.isReachable }
    }
}
