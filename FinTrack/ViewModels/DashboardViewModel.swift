//
//  DashboardViewModel.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import Foundation
import SwiftData

/// View model for the main dashboard screen
@Observable
final class DashboardViewModel {
    var categories: [BudgetCategory] = []
    var transactions: [Transaction] = []
    
    // Income properties
    var incomeAmount: String = "" {
        didSet {
            UserDefaults.standard.set(incomeAmount, forKey: "incomeAmount")
        }
    }
    
    var incomeFrequency: String = "monthly" {
        didSet {
            UserDefaults.standard.set(incomeFrequency, forKey: "incomeFrequency")
        }
    }
    
    var additionalIncome: String = "" {
        didSet {
            UserDefaults.standard.set(additionalIncome, forKey: "additionalIncome")
        }
    }
    
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadIncomeData()
        loadData()
    }
    
    /// Load income data from UserDefaults
    func loadIncomeData() {
        incomeAmount = UserDefaults.standard.string(forKey: "incomeAmount") ?? ""
        incomeFrequency = UserDefaults.standard.string(forKey: "incomeFrequency") ?? "monthly"
        additionalIncome = UserDefaults.standard.string(forKey: "additionalIncome") ?? ""
    }
    
    /// Calculate total monthly income
    func totalMonthlyIncome() -> Decimal {
        var total = Decimal(0)
        
        // Main income - support multiple amounts (comma-separated)
        let amounts = incomeAmount.isEmpty ? [] : incomeAmount.split(separator: ",").map(String.init)
        
        for amountString in amounts {
            guard let amount = Decimal(string: amountString.trimmingCharacters(in: .whitespaces)), amount > 0 else {
                continue
            }
            
            let frequency = incomeFrequency
            switch frequency {
            case "weekly":
                total += amount * Decimal(52) / Decimal(12) // 52 weeks / 12 months
            case "bi-weekly":
                total += amount * Decimal(26) / Decimal(12) // 26 bi-weeks / 12 months
            case "semi-monthly":
                total += amount * Decimal(2) // 2 per month
            case "monthly":
                total += amount
            default:
                total += amount
            }
        }
        
        // Additional income
        if let additional = Decimal(string: additionalIncome), additional > 0 {
            total += additional
        }
        
        return total
    }
    
    /// Load categories and transactions from SwiftData
    func loadData() {
        let descriptor = FetchDescriptor<BudgetCategory>(
            sortBy: [SortDescriptor(\.name)]
        )
        categories = (try? modelContext.fetch(descriptor)) ?? []
        
        let transactionDescriptor = FetchDescriptor<Transaction>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        transactions = (try? modelContext.fetch(transactionDescriptor)) ?? []
    }
    
    /// Get the current month's budget
    func currentMonthBudget() -> MonthlyBudget {
        let calendar = Calendar.current
        let now = Date()
        let month = calendar.component(.month, from: now)
        let year = calendar.component(.year, from: now)
        
        // Filter transactions for current month
        let monthTransactions = transactions.filter { transaction in
            let transactionDate = transaction.date
            let transactionMonth = calendar.component(.month, from: transactionDate)
            let transactionYear = calendar.component(.year, from: transactionDate)
            return transactionMonth == month && transactionYear == year
        }
        
        return MonthlyBudget(
            month: month,
            year: year,
            categories: categories,
            transactions: monthTransactions
        )
    }
    
    /// Get spent amount for a category in the current month
    func spentForCategory(_ category: BudgetCategory) -> Decimal {
        let budget = currentMonthBudget()
        return budget.spent(for: category)
    }
    
    /// Delete a transaction
    func deleteTransaction(_ transaction: Transaction) {
        modelContext.delete(transaction)
        try? modelContext.save()
        loadData()
    }
    
    /// Save a new transaction
    func saveTransaction(_ transaction: Transaction) {
        modelContext.insert(transaction)
        try? modelContext.save()
        loadData()
    }
}

