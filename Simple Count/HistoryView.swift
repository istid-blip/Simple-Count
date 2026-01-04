import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var context
    @Query(sort: \HistoryEntry.date, order: .reverse) var history: [HistoryEntry]
    
    @State private var showingClearConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                if history.isEmpty {
                    ContentUnavailableView(
                        "No History",
                        systemImage: "clock",
                        description: Text("Reset a counter to save it here.")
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

                            if entry.mode == "List" || entry.mode == "Players" {
                                let itemStrings = entry.value.components(separatedBy: ", ")
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(Array(itemStrings.enumerated()), id: \.offset) { index, itemString in
                                            let parts = itemString
                                                .replacingOccurrences(of: ":", with: "")
                                                .components(separatedBy: " ")
                                            
                                            if parts.count >= 2 {
                                                let label = parts[0]
                                                let score = parts[1]
                                                
                                                HStack(spacing: 6) {
                                                    Text(label)
                                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                                        .foregroundStyle(.white)
                                                        .frame(width: 32, height: 32)
                                                        .background(playerColors[index % playerColors.count])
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
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear History") {
                        showingClearConfirmation = true
                    }
                    .disabled(history.isEmpty)
                }
            }
            // UPDATED: Date-based deletion options
            .confirmationDialog("Clear History", isPresented: $showingClearConfirmation) {
                
                Button("Clear Older than 1 Month") {
                    deleteHistory(olderThan: .month)
                }
                
                Button("Clear Older than 1 Year") {
                    deleteHistory(olderThan: .year)
                }
                
                Button("Clear All", role: .destructive) {
                    deleteHistory(olderThan: .all)
                }
                
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Select which entries to delete.")
            }
        }
    }
    
    // Helper Enum for clarity
    enum DeleteOption {
        case month, year, all
    }

    // UPDATED: Logic to calculate dates and delete
    func deleteHistory(olderThan option: DeleteOption) {
        let now = Date()
        let calendar = Calendar.current
        
        withAnimation {
            switch option {
            case .all:
                // Efficiently delete everything
                try? context.delete(model: HistoryEntry.self)
                
            case .month:
                // Calculate date 1 month ago
                if let cutoffDate = calendar.date(byAdding: .month, value: -1, to: now) {
                    deleteItems(before: cutoffDate)
                }
                
            case .year:
                // Calculate date 1 year ago
                if let cutoffDate = calendar.date(byAdding: .year, value: -1, to: now) {
                    deleteItems(before: cutoffDate)
                }
            }
        }
    }
    
    // Helper to filter and delete items before a specific date
    func deleteItems(before date: Date) {
        let itemsToDelete = history.filter { $0.date < date }
        
        // If nothing matches, we could show an alert, but usually silent is fine
        for item in itemsToDelete {
            context.delete(item)
        }
    }
}
