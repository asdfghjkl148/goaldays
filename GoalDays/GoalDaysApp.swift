import SwiftUI

@main
struct GoalDaysApp: App {
    @StateObject private var store = GoalStore()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}
