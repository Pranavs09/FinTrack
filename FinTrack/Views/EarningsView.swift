//
//  EarningsView.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import SwiftUI

struct EarningsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var incomeAmounts: [String] // Array to store multiple income amounts
    @State private var incomeFrequency: String
    @State private var additionalIncome: String
    @State private var newAmountEntry: String = "" // Temporary field for adding new amount
    
    private let onSave: (String, String, String) -> Void
    
    init(
        incomeAmount: String,
        incomeFrequency: String,
        additionalIncome: String,
        onSave: @escaping (String, String, String) -> Void
    ) {
        // Initialize with existing amounts (support comma-separated values)
        let amounts = incomeAmount.isEmpty ? [] : incomeAmount.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        _incomeAmounts = State(initialValue: amounts)
        _incomeFrequency = State(initialValue: incomeFrequency)
        _additionalIncome = State(initialValue: additionalIncome)
        self.onSave = onSave
    }
    
    private var amountPlaceholder: String {
        switch incomeFrequency {
        case "weekly":
            return "1"
        case "bi-weekly":
            return "1"
        case "semi-monthly":
            return "1"
        case "monthly":
            return "1"
        default:
            return "1"
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                    VStack(spacing: 24) {
                        // Main Income Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Main income")
                                .font(.title2.weight(.bold))
                                .foregroundStyle(AppTheme.textPrimary)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Frequency")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(AppTheme.textSecondary)
                                
                                Picker("Frequency", selection: $incomeFrequency) {
                                    Text("Weekly").tag("weekly")
                                    Text("Bi-weekly").tag("bi-weekly")
                                    Text("Semi-monthly").tag("semi-monthly")
                                    Text("Monthly").tag("monthly")
                                }
                                .pickerStyle(.segmented)
                                .tint(AppTheme.accent)
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Amounts")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(AppTheme.textSecondary)
                                
                                // List of existing amounts
                                ForEach(Array(incomeAmounts.enumerated()), id: \.offset) { index, amount in
                                    HStack {
                                        TextField(amountPlaceholder, text: Binding(
                                            get: { incomeAmounts[index] },
                                            set: { incomeAmounts[index] = $0 }
                                        ))
                                        .keyboardType(.decimalPad)
                                        .textFieldStyle(.roundedBorder)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled()
                                        
                                        Button {
                                            incomeAmounts.remove(at: index)
                                        } label: {
                                            Image(systemName: "minus.circle.fill")
                                                .foregroundStyle(AppTheme.danger)
                                                .font(.title3)
                                        }
                                    }
                                }
                                
                                // Add new amount field
                                HStack {
                                    TextField(amountPlaceholder, text: $newAmountEntry)
                                        .keyboardType(.decimalPad)
                                        .textFieldStyle(.roundedBorder)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled()
                                        .submitLabel(.done)
                                        .onSubmit {
                                            addNewAmount()
                                        }
                                    
                                    Button {
                                        addNewAmount()
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .foregroundStyle(AppTheme.accent)
                                            .font(.title3)
                                    }
                                    .disabled(newAmountEntry.isEmpty)
                                }
                            }
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(AppTheme.glassFill)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(AppTheme.cardBorder, lineWidth: 1)
                        )
                        
                        // Additional Income Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Additional income")
                                .font(.title2.weight(.bold))
                                .foregroundStyle(AppTheme.textPrimary)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Amount")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(AppTheme.textSecondary)
                                
                                TextField("Additional income amount", text: $additionalIncome)
                                    .keyboardType(.decimalPad)
                                    .textFieldStyle(.roundedBorder)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .submitLabel(.done)
                            }
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(AppTheme.glassFill)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(AppTheme.cardBorder, lineWidth: 1)
                        )
                        
                        // Total Monthly Income Display
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Estimated monthly total")
                                .font(.title2.weight(.bold))
                                .foregroundStyle(AppTheme.textPrimary)
                            
                            HStack {
                                Text("After frequency adjustment")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(AppTheme.textSecondary)
                                
                                Spacer()
                                
                                Text(formatCurrency(calculateTotalMonthlyIncome()))
                                    .font(.system(size: 30, weight: .bold, design: .rounded))
                                    .foregroundStyle(AppTheme.gold)
                            }
                            
                            // Breakdown info
                            if !incomeAmounts.isEmpty || (!additionalIncome.isEmpty && Decimal(string: additionalIncome) != nil) {
                                Divider()
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    if !incomeAmounts.isEmpty {
                                        HStack {
                                            Text("Main income")
                                                .font(.caption)
                                                .foregroundStyle(AppTheme.textTertiary)
                                            Spacer()
                                            Text(formatCurrency(calculateMainIncomeMonthly()))
                                                .font(.caption)
                                                .foregroundStyle(AppTheme.textSecondary)
                                        }
                                    }
                                    
                                    if !additionalIncome.isEmpty, let additional = Decimal(string: additionalIncome), additional > 0 {
                                        HStack {
                                            Text("Additional income")
                                                .font(.caption)
                                                .foregroundStyle(AppTheme.textTertiary)
                                            Spacer()
                                            Text(formatCurrency(additional))
                                                .font(.caption)
                                                .foregroundStyle(AppTheme.textSecondary)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(AppTheme.cardBackground)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(AppTheme.cardBorder, lineWidth: 1)
                        )
                    }
                    .padding(16)
            }
            .financeScreenBackground()
            .navigationTitle("Earnings")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppTheme.cardBackground.opacity(0.88), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        // Combine all amounts into a single string (comma-separated) for storage
                        let combinedAmount = incomeAmounts.joined(separator: ",")
                        onSave(combinedAmount, incomeFrequency, additionalIncome)
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func addNewAmount() {
        guard !newAmountEntry.isEmpty, Decimal(string: newAmountEntry) != nil else {
            return
        }
        incomeAmounts.append(newAmountEntry)
        newAmountEntry = ""
    }
    
    private func calculateMainIncomeMonthly() -> Decimal {
        var total = Decimal(0)
        
        // Sum all income amounts for the selected frequency
        for amountString in incomeAmounts {
            guard let amount = Decimal(string: amountString), amount > 0 else {
                continue
            }
            
            switch incomeFrequency {
            case "weekly":
                // Weekly: Multiply by 52 weeks per year, then divide by 12 months
                total += amount * Decimal(52) / Decimal(12)
            case "bi-weekly":
                // Bi-weekly: Multiply by 26 pay periods per year, then divide by 12 months
                total += amount * Decimal(26) / Decimal(12)
            case "semi-monthly":
                // Semi-monthly: 2 pay periods per month
                total += amount * Decimal(2)
            case "monthly":
                // Monthly: Already monthly
                total += amount
            default:
                total += amount
            }
        }
        
        return total
    }
    
    private func calculateTotalMonthlyIncome() -> Decimal {
        var total = calculateMainIncomeMonthly()
        
        // Additional income is already monthly
        if let additional = Decimal(string: additionalIncome), additional > 0 {
            total += additional
        }
        
        return total
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = getCurrencySymbol()
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }
    
    private func getCurrencySymbol() -> String {
        UserDefaults.standard.string(forKey: "currencySymbol") ?? "$"
    }
}

#Preview {
    EarningsView(
        incomeAmount: "",
        incomeFrequency: "monthly",
        additionalIncome: "",
        onSave: { _, _, _ in }
    )
}

