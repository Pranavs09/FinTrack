//
//  MonthlyBudget.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import Foundation

/// Represents a monthly budget with computed totals
/// This is a Swift type (not a SwiftData model) used for calculations
struct MonthlyBudget {
    let month: Int
    let year: Int
    let categories: [BudgetCategory]
    let transactions: [Transaction]
    
    /// Total planned budget across all categories
    var totalPlanned: Decimal {
        categories.reduce(Decimal(0)) { $0 + $1.monthlyLimit }
    }
    
    /// Total spent this month (sum of all transactions in the month)
    var totalSpent: Decimal {
        transactions.reduce(Decimal(0)) { $0 + $1.amount }
    }
    
    /// Remaining budget for the month
    var remaining: Decimal {
        totalPlanned - totalSpent
    }
    
    /// Helper to check if a date falls within this budget month
    func isDateInMonth(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let dateComponents = calendar.dateComponents([.year, .month], from: date)
        return dateComponents.year == year && dateComponents.month == month
    }
    
    /// Get transactions for a specific category in this month
    func transactions(for category: BudgetCategory) -> [Transaction] {
        transactions.filter { $0.category?.id == category.id }
    }
    
    /// Get spent amount for a specific category
    func spent(for category: BudgetCategory) -> Decimal {
        transactions(for: category).reduce(Decimal(0)) { $0 + $1.amount }
    }
}

