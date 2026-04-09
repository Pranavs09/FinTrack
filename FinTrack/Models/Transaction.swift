//
//  Transaction.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import Foundation
import SwiftData

/// SwiftData model representing a single expense transaction
@Model
final class Transaction {
    @Attribute(.unique) var id: UUID
    var date: Date
    var amount: Decimal // Always positive; treated as an expense
    var note: String?
    var isRecurring: Bool
    var recurringInterval: String? // e.g., "monthly", "weekly"
    
    // Relationship: each transaction belongs to a category
    var category: BudgetCategory?
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        amount: Decimal,
        note: String? = nil,
        category: BudgetCategory? = nil,
        isRecurring: Bool = false,
        recurringInterval: String? = nil
    ) {
        self.id = id
        self.date = date
        self.amount = amount
        self.note = note
        self.category = category
        self.isRecurring = isRecurring
        self.recurringInterval = recurringInterval
    }
}

