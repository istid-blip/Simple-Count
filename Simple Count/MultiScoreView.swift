import SwiftUI
import SwiftData

struct MultiScoreView: View {
    let players: [Player]
    let playerColors: [Color]
    
    @Environment(\.modelContext) private var context
    
    var body: some View {
        VStack {
            if players.isEmpty {
                // UPDATED: Custom Empty State Text
                ContentUnavailableView(
                    "No Counters",
                    systemImage: "list.number",
                    description: Text("Tap + to add up to 4 counters")
                )
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.gray)
            } else {
                List {
                    ForEach(players) { player in
                        let index = players.firstIndex(of: player) ?? 0
                        
                        PlayerRow(
                            player: player,
                            index: index,
                            color: playerColors[index % playerColors.count]
                        )
                    }
                    .onDelete(perform: deletePlayer)
                }
                .listStyle(.plain)
            }
        }
    }
    
    private func deletePlayer(at offsets: IndexSet) {
        for index in offsets {
            context.delete(players[index])
        }
    }
}

struct PlayerRow: View {
    @Bindable var player: Player
    let index: Int
    let color: Color
    @FocusState private var isFocused: Bool
    
    // Character limit constant - change this to adjust the limit
    private let maxCharacters = 20
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                TextField("Counter Name", text: $player.name)
                    .font(.headline)
                    .textFieldStyle(.plain)
                    .focused($isFocused)
                    .submitLabel(.done)
                    .opacity(isFocused ? 0.6 : 1.0)
                    .animation(.easeInOut(duration: 0.2), value: isFocused)
                    .scaleEffect(isFocused ? 1.04 : 1.0)
                    .onChange(of: player.name) { oldValue, newValue in
                        // Limit the character count
                        if newValue.count > maxCharacters {
                            player.name = String(newValue.prefix(maxCharacters))
                        }
                    }
                    // If user clears the name, give it a default back
                    .onSubmit {
                        if player.name.isEmpty {
                            player.name = "Counter #\(index + 1)"
                        }
                    }
                
                Text("\(player.score)")
                    .font(.title.bold().monospaced())
            }
            Spacer()
            
            .contentShape(Rectangle())
            .onTapGesture {
                isFocused = false
            }
            
            HStack(spacing: 15) {
                Button {
                    player.score -= 1
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.gray)
                }
                .buttonStyle(.borderless) // Fixes button taps in Lists
                
                Button {
                    player.score += 1
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(color)
                }
                .buttonStyle(.borderless)
            }
        }
        .padding(.vertical, 8)
    }
}
