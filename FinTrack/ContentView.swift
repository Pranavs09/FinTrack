//
//  ContentView.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var hasCompletedOnboarding = OnboardingViewModel.hasCompletedOnboarding()
    
    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            }
        }
    }
}

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        TabView {
            DashboardView(modelContext: modelContext)
                .tabItem {
                    Label("Overview", systemImage: "chart.pie.fill")
                }
            
            IncomeCalculatorView()
                .tabItem {
                    Label("Calculator", systemImage: "function")
                }
            
            SettingsView(modelContext: modelContext)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(AppTheme.accent)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: BudgetCategory.self, Transaction.self, configurations: config)
    
    return ContentView()
        .modelContainer(container)
}
