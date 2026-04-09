//
//  BudgetCategory.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import Foundation
import SwiftData

/// SwiftData model representing a budget category (e.g., Groceries, Rent, Utilities)
@Model
final class BudgetCategory {
    @Attribute(.unique) var id: UUID
    var name: String
    var iconName: String // SF Symbol name like "cart", "house", "fork.knife"
    var monthlyLimit: Decimal
    var colorHex: String? // Optional custom color in hex format
    var isFixed: Bool // true for fixed bills like rent
    
    // Relationship: one category can have many transactions
    @Relationship(deleteRule: .nullify, inverse: \Transaction.category)
    var transactions: [Transaction]?
    
    init(
        id: UUID = UUID(),
        name: String,
        iconName: String,
        monthlyLimit: Decimal,
        colorHex: String? = nil,
        isFixed: Bool = false
    ) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.monthlyLimit = monthlyLimit
        self.colorHex = colorHex
        self.isFixed = isFixed
    }
}

