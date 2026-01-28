import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    
    // We still use the 'Player' class internally to avoid database crashes,
    // but we treat them as simple counters now.
    @Query(sort: \Player.dateCreated) private var players: [Player]
    @AppStorage("single_count") private var singleCount: Int = 0

    @State private var selectedModeIndex = 0
    @State private var showingResetAlert = false
    @State private var showingHistory = false

    private let maxPlayers = 4
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Mode", selection: $selectedModeIndex) {
                    Text("Single").tag(0)
                    Text("List").tag(1) // Renamed from "Players"
                }
                .pickerStyle(.segmented)
                .padding()

                ZStack {
                    if selectedModeIndex == 0 {
                        SingleScoreView(score: $singleCount)
                    } else {
                        MultiScoreView(players: players, playerColors: playerColors)
                    }
                }
                .animation(.easeInOut, value: selectedModeIndex)
                
                Spacer()
            }
            // Title changes based on mode
            .navigationTitle(selectedModeIndex == 0 ? "Counter" : "Score List")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { showingHistory = true } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                }

                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    if selectedModeIndex == 1 {
                        Button {
                            addCounter()
                        } label: {
                            Image(systemName: "plus") // Simple plus icon
                        }
                        .disabled(players.count >= maxPlayers)
                    }

                    Button(selectedModeIndex == 1 ? "Save All" : "Save") {
                        showingResetAlert = true
                    }
                    .disabled(selectedModeIndex == 1 && players.isEmpty)
                }
            }
            .alert("Save and reset", isPresented: $showingResetAlert) {
                Button("Save and reset", role: .destructive) {
                    if selectedModeIndex == 1 {
                        resetList()
                    } else {
                        resetSingle()
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text(selectedModeIndex == 1
                    ? "Save to history and reset all counters to zero?"
                    : "Save to history and reset counter to zero?"
                )
            }
            .sheet(isPresented: $showingHistory) {
                HistoryView()
            }
        }
    }
    
    func addCounter() {
            guard players.count < maxPlayers else { return }
            
            // Give it a default name like "Player 1", "Player 2"
            let newName = "Counter #\(players.count + 1)"
            
            context.insert(Player(name: newName, score: 0))
        }

    func resetSingle() {
        let entry = HistoryEntry(
            date: Date(),
            mode: "Single",
            value: "\(singleCount)"
        )
        context.insert(entry)
        singleCount = 0
    }

    func resetList() {
            // Updated format: Uses the actual custom name now!
            // "Dave: 5, Sarah: 3"
            let scoreString = players
                .map { "\($0.name): \($0.score)" }
                .joined(separator: ", ")

            let entry = HistoryEntry(
                date: Date(),
                mode: "List",
                value: scoreString
            )
            context.insert(entry)

            for player in players {
                player.score = 0
            }
        }
}
