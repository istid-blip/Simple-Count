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
                        HistoryEntryRow(entry: entry)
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
            .confirmationDialog("Clear History", isPresented: $showingClearConfirmation) {
                Button("Clear Older than 1 Month") { deleteHistory(olderThan: .month) }
                Button("Clear Older than 1 Year") { deleteHistory(olderThan: .year) }
                Button("Clear All", role: .destructive) { deleteHistory(olderThan: .all) }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Select which entries to delete.")
            }
        }
    }
    
    // --- Logic for deleting items ---
    enum DeleteOption { case month, year, all }

    func deleteHistory(olderThan option: DeleteOption) {
        let now = Date()
        let calendar = Calendar.current
        
        withAnimation {
            switch option {
            case .all:
                try? context.delete(model: HistoryEntry.self)
            case .month:
                if let cutoffDate = calendar.date(byAdding: .month, value: -1, to: now) {
                    deleteItems(before: cutoffDate)
                }
            case .year:
                if let cutoffDate = calendar.date(byAdding: .year, value: -1, to: now) {
                    deleteItems(before: cutoffDate)
                }
            }
        }
    }
    
    func deleteItems(before date: Date) {
        let itemsToDelete = history.filter { $0.date < date }
        for item in itemsToDelete {
            context.delete(item)
        }
    }
}

// Separate row view with editable name
struct HistoryEntryRow: View {
    @Bindable var entry: HistoryEntry
    @FocusState private var isFocused: Bool
    
    // Character limit for entry names
    private let maxCharacters = 15
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("Entry Name", text: $entry.mode)
                    .font(.headline)
                    .textFieldStyle(.plain)
                    .focused($isFocused)
                    .submitLabel(.done)
                    .onChange(of: entry.mode) { oldValue, newValue in
                        // Limit the character count
                        if newValue.count > maxCharacters {
                            entry.mode = String(newValue.prefix(maxCharacters))
                        }
                    }
                    .onSubmit {
                        isFocused = false
                    }
                
                Spacer()
                
                Text(entry.date, format: .dateTime.day().month().year().hour().minute())
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // Check if the value contains player data format (name: score, name: score)
            if entry.value.contains(": ") && entry.value.contains(", ") {
                PlayerScoresView(valueString: entry.value)
            } else {
                // Single Counter Mode
                Text(entry.value)
                    .font(.system(.title3, design: .monospaced))
                    .fontWeight(.semibold)
                    .padding(.top, 2)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            // Dismiss keyboard when tapping outside the text field
            isFocused = false
        }
    }
}

// Separate view to avoid type-checking complexity
struct PlayerScoresView: View {
    let valueString: String
    
    var body: some View {
        let itemStrings = valueString.components(separatedBy: ", ")
        
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(itemStrings.enumerated()), id: \.offset) { index, itemString in
                    let parts = itemString.components(separatedBy: ": ")
                    
                    if parts.count == 2 {
                        let name = parts[0]
                        let score = parts[1]
                        
                        HStack(spacing: 6) {
                            Text(name)
                                .fontWeight(.medium)
                                .font(.caption)
                                .foregroundColor(.white)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 10)
                                .background(playerColors[index % playerColors.count])
                                .clipShape(Capsule())
                            
                            Text(score)
                                .font(.caption)
                                .fontWeight(.bold)
                                .monospaced()
                                .foregroundColor(.primary)
                        }
                        .padding(.vertical, 2)
                        .padding(.horizontal, 6)
                        .background(playerColors[index % playerColors.count].opacity(0.2))
                        .clipShape(Capsule())
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }
}
