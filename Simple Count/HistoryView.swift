import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var context
    @Query(sort: \HistoryEntry.date, order: .reverse) var history: [HistoryEntry]

    var body: some View {
        NavigationStack {
            List {
                if history.isEmpty {
                    ContentUnavailableView(
                        "No History",
                        systemImage: "clock",
                        description: Text("Reset a game to save it here.")
                    )
                } else {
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
                                // Logic to parse "P1: 5, P2: 3" into visual bubbles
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
                                                    // Player Circle
                                                    Text(name)
                                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                                        .foregroundStyle(.white)
                                                        .frame(width: 32, height: 32)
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
                                // Simple Text for Single Mode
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
                    .disabled(history.isEmpty)
                }
            }
        }
    }
}
