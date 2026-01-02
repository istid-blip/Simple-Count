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

struct ContentView: View {

    @Environment(\.modelContext) private var context
    

    @Query(sort: \Player.dateCreated) private var players: [Player]
    

    @AppStorage("single_count") private var singleCount: Int = 0
    
    @State private var isMultiMode = false
    @State private var showingResetAlert = false
    @State private var showingHistory = false
    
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
                        ForEach(Array(players.enumerated()), id: \.element) { index, player in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Player \(index + 1)").font(.caption).foregroundColor(.secondary)
                                    Text("\(player.score)").font(.title.bold().monospaced())
                                }
                                Spacer()
                                HStack(spacing: 25) {
                                    Button(action: { player.score -= 1 }) {
                                        Image(systemName: "minus.circle.fill").font(.largeTitle).foregroundColor(.secondary)
                                    }
                                    Button(action: { player.score += 1 }) {
                                        Image(systemName: "plus.circle.fill").font(.largeTitle).foregroundColor(playerColors[index % playerColors.count])
                                    }
                                }
                                .buttonStyle(.borderless)
                            }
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
                    .onAppear {
                                            if players.isEmpty {
                                                context.insert(Player(score: 0))
                                                context.insert(Player(score: 0))
                                            }
                                        }
                } else {
                    VStack {
                        Spacer().frame(height: 40)
                        Text("\(singleCount)").font(.system(size: 140, weight: .bold, design: .monospaced)).minimumScaleFactor(0.5)
                        Spacer().frame(height: 40)
                        HStack(spacing: 60) {
                            Button(action: { singleCount -= 1 }) {
                                Image(systemName: "minus.circle.fill").resizable().frame(width: 100, height: 100).foregroundColor(.secondary)
                            }
                            Button(action: { singleCount += 1 }) {
                                Image(systemName: "plus.circle.fill").resizable().frame(width: 100, height: 100).foregroundColor(.blue)
                            }
                        }
                        Spacer()
                    }
                }
            }
            .navigationTitle("Simple Count")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Button {
                        showingHistory = true
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                }
                
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    if isMultiMode {
                        Button(action: { addPlayer() }) {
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
                    if isMultiMode { resetPlayers() } else { resetSingle() }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text(isMultiMode ? "This will reset all player scores to zero." : "This will reset the counter to zero.")
            }
            .sheet(isPresented: $showingHistory) {
                HistoryView()
            }
        }
    }
    
    
    func addPlayer() {
        let newPlayer = Player(score: 0)
        context.insert(newPlayer)
    }
    
    func resetSingle() {
       
        let entry = HistoryEntry(date: Date(), mode: "Single", value: "\(singleCount)")
        context.insert(entry)
        
        singleCount = 0
    }
    
    func resetPlayers() {
       
        let scoreString = players.enumerated()
            .map { "P\($0 + 1): \($1.score)" }
            .joined(separator: ", ")
        
        
        let entry = HistoryEntry(date: Date(), mode: "Players", value: scoreString)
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
