import SwiftUI
import Observation

// 1. DATA MODEL
struct Player: Identifiable, Codable {
    var id = UUID()
    var score: Int = 0
}

// 2. DATA MANAGER
@Observable
class ScoreManager {
    private let singleKey = "single_count"
    private let multiKey = "multi_scores"
    
    var singleCount: Int = 0
    var players: [Player] = [Player(), Player()]

    init() { load() }

    func updateSingle(delta: Int) {
        singleCount += delta
        saveSingle()
    }

    func resetSingle() {
        singleCount = 0
        saveSingle()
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

    func resetPlayers() {
        for index in players.indices {
            players[index].score = 0
        }
        saveMulti()
    }

    private func saveSingle() {
        UserDefaults.standard.set(singleCount, forKey: singleKey)
    }
    
    func saveMulti() {
        if let encoded = try? JSONEncoder().encode(players) {
            UserDefaults.standard.set(encoded, forKey: multiKey)
        }
    }
    
    private func load() {
        singleCount = UserDefaults.standard.integer(forKey: singleKey)
        if let data = UserDefaults.standard.data(forKey: multiKey),
           let decoded = try? JSONDecoder().decode([Player].self, from: data) {
            players = decoded
        }
    }
}

// 3. MAIN INTERFACE
struct ContentView: View {
    @State private var manager = ScoreManager()
    @State private var isMultiMode = false
    @State private var showingResetAlert = false
    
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
                        Text("\(manager.singleCount)")
                            .font(.system(size: 140, weight: .bold, design: .monospaced))
                            .minimumScaleFactor(0.5)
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
            .navigationTitle("Simple Count") // Updated app title
            .toolbar {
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
                    if isMultiMode {
                        manager.resetPlayers()
                    } else {
                        manager.resetSingle()
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text(isMultiMode ? "This will reset all player scores to zero." : "This will reset the counter to zero.")
            }
        }
    }
}
