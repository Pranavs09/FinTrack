//
//  FinTrackApp.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import SwiftUI
import SwiftData

@main
struct FinTrackApp: App {
    // Configure SwiftData model container
    let container: ModelContainer
    
    init() {
        let schema = Schema([BudgetCategory.self, Transaction.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(container)
                .tint(AppTheme.accent)
                .preferredColorScheme(.light)
        }
    }
}
