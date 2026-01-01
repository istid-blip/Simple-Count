import SwiftUI
import Observation

// --- 1. MODELS ---
struct Player: Identifiable, Codable {
    var id = UUID()
    var score: Int = 0
}

// NEW: Blueprint for a history record
struct HistoryEntry: Identifiable, Codable {
    var id = UUID()
    let date: Date
    let mode: String
    let value: String
}

// --- 2. DATA MANAGER ---
@Observable
class ScoreManager {
    private let singleKey = "single_count"
    private let multiKey = "multi_scores"
    private let historyKey = "history_log" // NEW: Key for saving history
    
    var singleCount: Int = 0
    var players: [Player] = [Player(), Player()]
    var history: [HistoryEntry] = [] // NEW: The list of past resets

    init() { load() }

    func updateSingle(delta: Int) {
        singleCount += delta
        saveSingle()
    }

    // NEW: Log the score before resetting single
    func resetSingle() {
        let entry = HistoryEntry(date: Date(), mode: "Single", value: "\(singleCount)")
        history.insert(entry, at: 0)
        singleCount = 0
        saveSingle()
        saveHistory()
    }

    func updateMulti(playerID: UUID, delta: Int) {
        if let index = players.firstIndex(where: { $0.id == playerID }) {
            players[index].score += delta
            saveMulti()
        }
    }

    func addPlayer() {
        players.append(Player())
        saveMulti()
    }

    // NEW: Log all player scores before resetting
    func resetPlayers() {
        let scoreString = players.enumerated()
            .map { "P\($0 + 1): \($1.score)" }
            .joined(separator: ", ")
        
        let entry = HistoryEntry(date: Date(), mode: "Players", value: scoreString)
        history.insert(entry, at: 0)
        
        for index in players.indices {
            players[index].score = 0
        }
        saveMulti()
        saveHistory()
    }
    
    // NEW: Clear history function
    func clearHistory() {
        history.removeAll()
        saveHistory()
    }

    private func saveSingle() { UserDefaults.standard.set(singleCount, forKey: singleKey) }
    
    func saveMulti() {
        if let encoded = try? JSONEncoder().encode(players) {
            UserDefaults.standard.set(encoded, forKey: multiKey)
        }
    }

    // NEW: Save history to memory
    func saveHistory() {
        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: historyKey)
        }
    }
    
    private func load() {
        singleCount = UserDefaults.standard.integer(forKey: singleKey)
        
        if let data = UserDefaults.standard.data(forKey: multiKey),
           let decoded = try? JSONDecoder().decode([Player].self, from: data) {
            players = decoded
        }
        
        // NEW: Load history from memory
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([HistoryEntry].self, from: data) {
            history = decoded
        }
    }
}

// --- 3. MAIN INTERFACE ---
struct ContentView: View {
    @State private var manager = ScoreManager()
    @State private var isMultiMode = false
    @State private var showingResetAlert = false
    @State private var showingHistory = false // NEW: This is the "switch" for the history window
    
    let playerColors: [Color] = [.blue, .red, .green, .orange, .purple, .pink, .teal]
    
    var body: some View {
        NavigationStack {
            VStack {
                Picker("Mode", selection: $isMultiMode) {
                    Text("Single").tag(false)
                    Text("Players").tag(true)
                }
                .pickerStyle(.segmented)
                .padding()

                if isMultiMode {
                    List {
                        ForEach(Array(manager.players.enumerated()), id: \.element.id) { index, player in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Player \(index + 1)").font(.caption).foregroundColor(.secondary)
                                    Text("\(player.score)").font(.title.bold().monospaced())
                                }
                                Spacer()
                                HStack(spacing: 25) {
                                    Button(action: { manager.updateMulti(playerID: player.id, delta: -1) }) {
                                        Image(systemName: "minus.circle.fill").font(.largeTitle).foregroundColor(.secondary)
                                    }
                                    Button(action: { manager.updateMulti(playerID: player.id, delta: 1) }) {
                                        Image(systemName: "plus.circle.fill").font(.largeTitle).foregroundColor(playerColors[index % playerColors.count])
                                    }
                                }
                                .buttonStyle(.borderless)
                            }
                            .padding(.vertical, 8)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                if manager.players.count > 2 {
                                    Button(role: .destructive) {
                                        manager.players.removeAll(where: { $0.id == player.id })
                                        manager.saveMulti()
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                } else {
                    VStack {
                        Spacer().frame(height: 40)
                        Text("\(manager.singleCount)").font(.system(size: 140, weight: .bold, design: .monospaced)).minimumScaleFactor(0.5)
                        Spacer().frame(height: 40)
                        HStack(spacing: 60) {
                            Button(action: { manager.updateSingle(delta: -1) }) {
                                Image(systemName: "minus.circle.fill").resizable().frame(width: 100, height: 100).foregroundColor(.secondary)
                            }
                            Button(action: { manager.updateSingle(delta: 1) }) {
                                Image(systemName: "plus.circle.fill").resizable().frame(width: 100, height: 100).foregroundColor(.blue)
                            }
                        }
                        Spacer()
                    }
                }
            }
            .navigationTitle("Simple Count")
            .toolbar {
                // NEW: History Button on the top left
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Button {
                        showingHistory = true
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                }
                
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    if isMultiMode {
                        Button(action: { manager.addPlayer() }) {
                            Image(systemName: "person.badge.plus")
                        }
                    }
                    Button(isMultiMode ? "Reset All" : "Reset") {
                        showingResetAlert = true
                    }
                }
            }
            .alert("Are you sure?", isPresented: $showingResetAlert) {
                Button("Reset", role: .destructive) {
                    if isMultiMode { manager.resetPlayers() } else { manager.resetSingle() }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text(isMultiMode ? "This will reset all player scores to zero." : "This will reset the counter to zero.")
            }
            // NEW: The popup window (sheet) for history
            .sheet(isPresented: $showingHistory) {
                HistoryView(manager: manager)
            }
        }
    }
}

// --- 4. NEW HISTORY VIEW ---
struct HistoryView: View {
    var manager: ScoreManager
    @Environment(\.dismiss) var dismiss // Helps close the window

    var body: some View {
        NavigationStack {
            List(manager.history) { entry in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(entry.mode)
                            .font(.headline)
                        Spacer()
                        Text(entry.date, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Text(entry.value)
                        .font(.system(.body, design: .monospaced))
                }
                .padding(.vertical, 4)
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear All", role: .destructive) {
                        manager.clearHistory()
                    }
                }
            }
        }
    }
}
