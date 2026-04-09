//
//  Decimal+Extensions.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import Foundation

extension Decimal {
    /// Initialize a Decimal from a string representation
    init?(string: String) {
        // Try using NumberFormatter first (handles various formats)
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale.current
        
        if let number = formatter.number(from: string) {
            self = number.decimalValue
        } else {
            // Fallback: try direct Decimal initializer with locale
            let trimmed = string.trimmingCharacters(in: .whitespaces)
            if let value = Decimal(string: trimmed, locale: Locale.current) {
                self = value
            } else {
                return nil
            }
        }
    }
}

