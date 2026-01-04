import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    
    // We keep the Data Source here so the parent owns the data
    @Query(sort: \Player.dateCreated) private var players: [Player]
    @AppStorage("single_count") private var singleCount: Int = 0

    // 0 = Single Mode, 1 = Players Mode
    @State private var selectedModeIndex = 0
    
    @State private var showingResetAlert = false
    @State private var showingHistory = false

    private let maxPlayers = 4
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // MARK: - Picker
                Picker("Mode", selection: $selectedModeIndex) {
                    Text("Single").tag(0)
                    Text("Players").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()

                // MARK: - Content Area
                // We use a ZStack + if/else instead of TabView.
                // This removes the "Page Swipe" gesture, which fixes the "Row Delete" gesture.
                ZStack {
                    if selectedModeIndex == 0 {
                        SingleScoreView(score: $singleCount)
                    } else {
                        MultiScoreView(players: players, playerColors: playerColors)
                    }
                }
                // This adds a fade animation when switching modes
                .animation(.easeInOut, value: selectedModeIndex)
                
                Spacer()
            }
            .navigationTitle(selectedModeIndex == 0 ? "Simple Count" : "Player Scores")
            .toolbar {
                // Leading: History Button
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingHistory = true
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                }

                // Trailing: Add Player & Reset
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    
                    if selectedModeIndex == 1 {
                        Button {
                            addPlayer()
                        } label: {
                            Image(systemName: "person.badge.plus")
                        }
                        .disabled(players.count >= maxPlayers)
                    }

                    Button(selectedModeIndex == 1 ? "Reset All" : "Reset") {
                        showingResetAlert = true
                    }
                    .disabled(selectedModeIndex == 1 && players.isEmpty)
                }
            }
            .alert("Reset", isPresented: $showingResetAlert) {
                Button("Reset", role: .destructive) {
                    if selectedModeIndex == 1 {
                        resetPlayers()
                    } else {
                        resetSingle()
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text(selectedModeIndex == 1
                    ? "Reset all player scores to zero and save to history?"
                    : "Reset counter to zero and save to history?"
                )
            }
            .sheet(isPresented: $showingHistory) {
                HistoryView()
            }
        }
    }

    // MARK: - Logic Helper Functions
    
    func addPlayer() {
        guard players.count < maxPlayers else { return }
        context.insert(Player(score: 0))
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

    func resetPlayers() {
        let scoreString = players.enumerated()
            .map { "P\($0 + 1): \($1.score)" }
            .joined(separator: ", ")

        let entry = HistoryEntry(
            date: Date(),
            mode: "Players",
            value: scoreString
        )
        context.insert(entry)

        for player in players {
            player.score = 0
        }
    }
}
