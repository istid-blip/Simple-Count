import SwiftUI
import SwiftData

@main
struct Simple_CountApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Player.self, HistoryEntry.self])
    }
}
