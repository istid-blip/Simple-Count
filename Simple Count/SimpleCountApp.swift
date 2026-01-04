import SwiftUI
import SwiftData

@main
struct SimpleCountApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Player.self, HistoryEntry.self])
    }
}
