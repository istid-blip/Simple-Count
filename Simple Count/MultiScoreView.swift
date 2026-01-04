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

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                // UPDATED: "Counter #X"
                Text("Counter #\(index + 1)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .monospaced()

                Text("\(player.score)")
                    .font(.title.bold().monospaced())
            }

            Spacer()
            .contentShape(Rectangle())

            HStack(spacing: 15) {
                Button {
                    player.score -= 1
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.gray)
                }

                Button {
                    player.score += 1
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(color)
                }
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 8)
    }
}
