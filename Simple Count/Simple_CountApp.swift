//
//  Simple_CountApp.swift
//  Simple Count
//
//  Created by Frode Halrynjo on 31/12/2025.
//

import SwiftUI
import SwiftData

@main
struct SimpleCountApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // This line creates the database
        .modelContainer(for: [Player.self, HistoryEntry.self])
    }
}
