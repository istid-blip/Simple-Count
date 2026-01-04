import SwiftUI
import SwiftData

@Model
class Player {
    var score: Int
    var dateCreated: Date = Date()
    
    init(score: Int = 0) {
        self.score = score
    }
}

@Model
class HistoryEntry {
    var date: Date
    var mode: String
    var value: String
    
    init(date: Date, mode: String, value: String) {
        self.date = date
        self.mode = mode
        self.value = value
    }
}

let playerColors: [Color] = [.blue, .red, .green, .orange, .purple, .pink, .teal]


struct ContentView: View {

    @Environment(\.modelContext) private var context
    @Query(sort: \Player.dateCreated) private var players: [Player]

    @AppStorage("single_count") private var singleCount: Int = 0

    @State private var isMultiMode = false
    @State private var showingResetAlert = false
    @State private var showingHistory = false



    private let maxPlayers = 4

    
   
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
                    if players.isEmpty {
                        ContentUnavailableView(
                            "No Players",
                            systemImage: "person.badge.plus",
                            description: Text("Tap + to add players")
                        )
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.blue)
                    

                    } else {
                        List {
                            ForEach(players) { player in
                                let index = players.firstIndex(of: player) ?? 0
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("Player \(index + 1)")
                                            .font(.caption)
                                            .foregroundColor(.secondary)

                                        Text("\(player.score)")
                                            .font(.title.bold().monospaced())
                                    }

                                    Spacer()

                                    HStack(spacing: 25) {
                                        Button {
                                            player.score -= 1
                                        } label: {
                                            Image(systemName: "minus.circle.fill")
                                                .font(.largeTitle)
                                                .foregroundColor(.secondary)
                                        }

                                        Button {
                                            player.score += 1
                                        } label: {
                                            Image(systemName: "plus.circle.fill")
                                                .font(.largeTitle)
                                                .foregroundColor(
                                                    playerColors[index % playerColors.count]
                                                )
                                        }
                                    }
                                    .buttonStyle(.borderless)
                                }
                                .listRowSeparator(index == players.count - 1 ? .hidden : .visible, edges: .bottom)
                                .padding(.vertical, 8)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        context.delete(player)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .listStyle(.plain)
                        
                    }
                } else {
                    VStack {
                        Spacer().frame(height: 40)

                        Text("\(singleCount)")
                            .font(.system(size: 140, weight: .bold, design: .monospaced))
                            .minimumScaleFactor(0.5)

                        Spacer().frame(height: 40)

                        HStack(spacing: 60) {
                            Button {
                                singleCount -= 1
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .resizable()
                                    .frame(width: 100, height: 100)
                                    .foregroundColor(.secondary)
                            }

                            Button {
                                singleCount += 1
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .resizable()
                                    .frame(width: 100, height: 100)
                                    .foregroundColor(.blue)
                            }
                        }

                        Spacer()
                    }
                }
            }
            .navigationTitle("Simple Count")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingHistory = true
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                }

                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    if isMultiMode {
                        Button {
                            addPlayer()
                        } label: {
                            Image(systemName: "person.badge.plus")
                        }
                        .disabled(players.count >= maxPlayers)
                    }


                    Button(isMultiMode ? "Reset All" : "Reset") {
                        showingResetAlert = true
                    }
                    .disabled(isMultiMode && players.isEmpty)
                }
            }
            .alert("Reset", isPresented: $showingResetAlert) {
                Button("Reset", role: .destructive) {
                    if isMultiMode {
                        resetPlayers()
                    } else {
                        resetSingle()
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text(
                    isMultiMode
                    ? "This will reset all player scores to zero and save the current scores to history"
                    : "This will reset the counter to zero and save the score to history."
                )
            }
            .sheet(isPresented: $showingHistory) {
                HistoryView()
            }
        }
    }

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

struct HistoryView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var context
    @Query(sort: \HistoryEntry.date, order: .reverse) var history: [HistoryEntry]

    var body: some View {
        NavigationStack {
            List {
                ForEach(history) { entry in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(entry.mode)
                                .font(.headline)
                            Spacer()
                            Text(entry.date, format: .dateTime.day().month().year().hour().minute())
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        if entry.mode == "Players" {
                            let playerStrings = entry.value.components(separatedBy: ", ")
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(Array(playerStrings.enumerated()), id: \.offset) { index, playerString in

                                        let parts = playerString
                                            .replacingOccurrences(of: ":", with: "")
                                            .components(separatedBy: " ")
                                        
                                        if parts.count >= 2 {
                                            let name = parts[0] // "P1"
                                            let score = parts[1] // "5"
                                            
                                            HStack(spacing: 6) {
                                                // THE BUBBLE (Name Only)
                                                Text(name)
                                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                                    .foregroundStyle(.white)
                                                    .frame(width: 32, height: 32) // Fixed size = Perfect Circle
                                                    .background(
                                                        playerColors[index % playerColors.count]
                                                    )
                                                    .clipShape(Circle())

                                                Text(score)
                                                    .font(.system(.body, design: .monospaced))
                                                    .fontWeight(.medium)
                                            }
                                            .padding(.trailing, 4)
                                        }
                                    }
                                }
                            }
                        
                        } else {
                            Text(entry.value)
                                .font(.system(.title3, design: .monospaced))
                                .fontWeight(.semibold)
                                .padding(.top, 2)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        context.delete(history[index])
                    }
                }
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear All", role: .destructive) {
                        try? context.delete(model: HistoryEntry.self)
                    }
                }
            }
        }
    }
}
