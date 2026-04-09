//
//  CategoryDetailViewModel.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import Foundation
import SwiftData

/// View model for category detail screen
@Observable
final class CategoryDetailViewModel {
    var transactions: [Transaction] = []
    
    private let _category: BudgetCategory
    private let modelContext: ModelContext
    
    init(category: BudgetCategory, modelContext: ModelContext) {
        self._category = category
        self.modelContext = modelContext
        loadTransactions()
    }
    
    /// Load transactions for this category in the current month
    func loadTransactions() {
        let calendar = Calendar.current
        let now = Date()
        let month = calendar.component(.month, from: now)
        let year = calendar.component(.year, from: now)
        let categoryId = _category.id
        
        let descriptor = FetchDescriptor<Transaction>(
            predicate: #Predicate<Transaction> { transaction in
                transaction.category?.id == categoryId
            },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        
        let allTransactions = (try? modelContext.fetch(descriptor)) ?? []
        
        // Filter to current month
        transactions = allTransactions.filter { transaction in
            let transactionDate = transaction.date
            let transactionMonth = calendar.component(.month, from: transactionDate)
            let transactionYear = calendar.component(.year, from: transactionDate)
            return transactionMonth == month && transactionYear == year
        }
    }
    
    /// Get the category
    var category: BudgetCategory {
        _category
    }
    
    /// Get total spent for this category in current month
    var totalSpent: Decimal {
        transactions.reduce(Decimal(0)) { $0 + $1.amount }
    }
    
    /// Get remaining budget
    var remaining: Decimal {
        max(Decimal(0), category.monthlyLimit - totalSpent)
    }
    
    /// Get progress percentage (0.0 to 1.0)
    var progress: Double {
        guard category.monthlyLimit > 0 else { return 0.0 }
        let spent = totalSpent
        let limit = category.monthlyLimit
        return min(1.0, Double(truncating: spent as NSDecimalNumber) / Double(truncating: limit as NSDecimalNumber))
    }
    
    /// Delete a transaction
    func deleteTransaction(_ transaction: Transaction) {
        modelContext.delete(transaction)
        try? modelContext.save()
        loadTransactions()
    }
    
    /// Save a new transaction
    func saveTransaction(_ transaction: Transaction) {
        modelContext.insert(transaction)
        try? modelContext.save()
        loadTransactions()
    }
}

