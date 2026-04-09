//
//  SettingsViewModel.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import Foundation
import SwiftData

/// View model for settings screen
@Observable
final class SettingsViewModel {
    var categories: [BudgetCategory] = []
    var currencySymbol: String = "$"
    var firstDayOfMonth: Int = 1
    
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadData()
        loadSettings()
    }
    
    /// Load categories from SwiftData
    func loadData() {
        let descriptor = FetchDescriptor<BudgetCategory>(
            sortBy: [SortDescriptor(\.name)]
        )
        categories = (try? modelContext.fetch(descriptor)) ?? []
    }
    
    /// Load app settings from UserDefaults
    func loadSettings() {
        currencySymbol = UserDefaults.standard.string(forKey: "currencySymbol") ?? "$"
        firstDayOfMonth = UserDefaults.standard.integer(forKey: "firstDayOfMonth")
        if firstDayOfMonth == 0 {
            firstDayOfMonth = 1 // Default to 1st of month
        }
    }
    
    /// Save app settings to UserDefaults
    func saveSettings() {
        UserDefaults.standard.set(currencySymbol, forKey: "currencySymbol")
        UserDefaults.standard.set(firstDayOfMonth, forKey: "firstDayOfMonth")
    }
    
    /// Add a new category
    func addCategory(_ category: BudgetCategory) {
        modelContext.insert(category)
        try? modelContext.save()
        loadData()
    }
    
    /// Update an existing category
    func updateCategory(_ category: BudgetCategory) {
        try? modelContext.save()
        loadData()
    }
    
    /// Delete a category
    func deleteCategory(_ category: BudgetCategory) {
        modelContext.delete(category)
        try? modelContext.save()
        loadData()
    }
}

