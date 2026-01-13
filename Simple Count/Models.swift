import SwiftUI
import SwiftData

// Global constant for colors
let playerColors: [Color] = [.blue, .red, .green, .orange, .purple, .pink, .teal]

@Model
class Player {
    var name: String // <--- NEW
    var score: Int
    var dateCreated: Date = Date()
    
    // Update init to accept a name
    init(name: String, score: Int = 0) {
        self.name = name
        self.score = score
    }
}

@Model
class HistoryEntry {
    var date: Date
    var mode: String // "Single" or "Players"
    var value: String // "5" or "P1: 5, P2: 3"
    
    init(date: Date, mode: String, value: String) {
        self.date = date
        self.mode = mode
        self.value = value
    }
}
