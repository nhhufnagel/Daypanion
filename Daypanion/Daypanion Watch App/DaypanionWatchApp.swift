import SwiftUI

@main
struct DaypanionWatchApp: App {
    @StateObject private var store = WatchStore()

    var body: some Scene {
        WindowGroup {
            WatchTodayView()
                .environmentObject(store)
        }
    }
}
