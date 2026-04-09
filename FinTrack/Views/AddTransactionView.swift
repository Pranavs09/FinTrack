//
//  AddTransactionView.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import SwiftUI
import SwiftData

struct AddTransactionView: View {
    let categories: [BudgetCategory]
    let preselectedCategory: BudgetCategory?
    let onSave: (Transaction) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var amount: String = ""
    @State private var selectedCategory: BudgetCategory?
    @State private var date: Date = Date()
    @State private var note: String = ""
    @State private var isRecurring: Bool = false
    @State private var recurringInterval: String = "monthly"
    
    private let recurringIntervals = ["weekly", "monthly"]
    
    init(
        categories: [BudgetCategory],
        preselectedCategory: BudgetCategory? = nil,
        onSave: @escaping (Transaction) -> Void
    ) {
        self.categories = categories
        self.preselectedCategory = preselectedCategory
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Optimize form rendering for faster keyboard response
                Section("Amount") {
                    TextField("0.00", text: $amount)
                        .keyboardType(.decimalPad)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                }
                
                Section("Category") {
                    if let preselected = preselectedCategory {
                        HStack {
                            Image(systemName: preselected.iconName)
                            Text(preselected.name)
                        }
                        .foregroundColor(.secondary)
                    } else {
                        Picker("Category", selection: $selectedCategory) {
                            Text("Select a category").tag(nil as BudgetCategory?)
                            ForEach(categories) { category in
                                HStack {
                                    Image(systemName: category.iconName)
                                    Text(category.name)
                                }
                                .tag(category as BudgetCategory?)
                            }
                        }
                    }
                }
                
                Section("Date") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
                
                Section("Note") {
                    TextField("Optional note", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                        .textInputAutocapitalization(.sentences)
                        .submitLabel(.done)
                }
                
                Section("Recurring") {
                    Toggle("Recurring transaction", isOn: $isRecurring)
                    
                    if isRecurring {
                        Picker("Interval", selection: $recurringInterval) {
                            ForEach(recurringIntervals, id: \.self) { interval in
                                Text(interval.capitalized).tag(interval)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTransaction()
                    }
                    .disabled(!isValid)
                }
            }
        }
        .onAppear {
            selectedCategory = preselectedCategory
        }
    }
    
    // MARK: - Validation
    
    private var isValid: Bool {
        guard let amountValue = Decimal(string: amount), amountValue > 0 else {
            return false
        }
        
        if preselectedCategory == nil {
            return selectedCategory != nil
        }
        
        return true
    }
    
    // MARK: - Actions
    
    private func saveTransaction() {
        guard let amountValue = Decimal(string: amount), amountValue > 0 else {
            return
        }
        
        let category = preselectedCategory ?? selectedCategory
        guard let category = category else {
            return
        }
        
        let transaction = Transaction(
            amount: amountValue,
            note: note.isEmpty ? nil : note,
            category: category,
            isRecurring: isRecurring,
            recurringInterval: isRecurring ? recurringInterval : nil
        )
        transaction.date = date
        
        onSave(transaction)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: BudgetCategory.self, Transaction.self, configurations: config)
    
    let sampleCategory = BudgetCategory(name: "Groceries", iconName: "cart", monthlyLimit: Decimal(500))
    container.mainContext.insert(sampleCategory)
    
    return AddTransactionView(
        categories: [sampleCategory],
        onSave: { _ in }
    )
    .modelContainer(container)
}

