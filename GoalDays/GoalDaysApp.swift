import SwiftUI

@main
struct GoalDaysApp: App {
    @StateObject private var store = GoalStore()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
