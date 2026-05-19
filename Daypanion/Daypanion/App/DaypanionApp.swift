import SwiftUI

@main
struct DaypanionApp: App {
    private let store    = HabitStore.shared
    @StateObject private var appState = AppState()

    init() {
        _ = WatchSessionManager.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(appState)
        }
    }
}
