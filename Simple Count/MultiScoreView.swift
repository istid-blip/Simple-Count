import SwiftUI
import SwiftData

struct MultiScoreView: View {
    let players: [Player]
    let playerColors: [Color]
    
    @Environment(\.modelContext) private var context

    var body: some View {
        VStack {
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
                        
                        PlayerRow(
                            player: player,
                            index: index,
                            color: playerColors[index % playerColors.count]
                        )
                    }
                    // This creates the standard "Swipe to Delete" behavior
                    .onDelete(perform: deletePlayer)
                }
                .listStyle(.plain)
            }
        }
    }
    
    // Helper function to handle the deletion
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
                Text("Player \(index + 1)")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text("\(player.score)")
                    .font(.title.bold().monospaced())
            }

            Spacer()
            // This ensures the empty space is tappable/swipeable
            .contentShape(Rectangle())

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
                        .foregroundColor(color)
                }
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 8)
    }
}
