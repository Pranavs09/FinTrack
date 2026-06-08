//
//  SettingsView.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: SettingsViewModel
    @State private var showingAddCategory = false
    @State private var editingCategory: BudgetCategory?
    @AppStorage("isLoggedIn") private var isLoggedIn = false
    
    init(modelContext: ModelContext) {
        _viewModel = State(initialValue: SettingsViewModel(modelContext: modelContext))
    }
    
    var body: some View {
        NavigationStack {
            Form {
                    // App Settings Section
                    Section("App Settings") {
                    HStack {
                        Text("Currency Symbol")
                        Spacer()
                        TextField("$", text: $viewModel.currencySymbol)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.done)
                    }
                    
                    Picker("First Day of Month", selection: $viewModel.firstDayOfMonth) {
                        ForEach(1...28, id: \.self) { day in
                            Text("\(day)").tag(day)
                        }
                    }
                }
                .onChange(of: viewModel.currencySymbol) { _, _ in
                    viewModel.saveSettings()
                }
                .onChange(of: viewModel.firstDayOfMonth) { _, _ in
                    viewModel.saveSettings()
                }
                
                // Categories Section
                Section("Categories") {
                    if viewModel.categories.isEmpty {
                        Text("No categories yet. Add one to get started.")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(viewModel.categories) { category in
                            NavigationLink {
                                CategoryEditView(
                                    category: category,
                                    onSave: { updatedCategory in
                                        viewModel.updateCategory(updatedCategory)
                                    }
                                )
                            } label: {
                                CategoryRow(category: category, currencySymbol: viewModel.currencySymbol)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                viewModel.deleteCategory(viewModel.categories[index])
                            }
                        }
                    }
                }
                
                // Add Category Button
                Section {
                    Button {
                        showingAddCategory = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Category")
                        }
                    }
                }
                
                // Account Section
                Section("Account") {
                    if let fullName = LoginViewModel.getUserFullName() {
                        HStack {
                            Text("Name")
                            Spacer()
                            Text(fullName)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if let email = LoginViewModel.getSavedEmail() {
                        HStack {
                            Text("Email")
                            Spacer()
                            Text(email)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Button(role: .destructive) {
                        LoginViewModel.logout()
                        isLoggedIn = false
                    } label: {
                        HStack {
                            Image(systemName: "arrow.right.square")
                            Text("Logout")
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingAddCategory) {
                CategoryEditView(
                    category: nil,
                    onSave: { newCategory in
                        viewModel.addCategory(newCategory)
                        showingAddCategory = false
                    }
                )
                .transaction { transaction in
                    transaction.animation = .easeInOut(duration: 0.2)
                }
            }
            .onAppear {
                viewModel.loadData()
            }
            .scrollContentBackground(.hidden)
            .financeScreenBackground()
            .toolbarBackground(AppTheme.cardBackground.opacity(0.88), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
        }
    }
}

struct CategoryRow: View {
    let category: BudgetCategory
    let currencySymbol: String
    
    var body: some View {
        HStack {
            Image(systemName: category.iconName)
                .foregroundStyle(AppTheme.accent)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(category.name)
                    .font(.body)
                
                Text("Limit: \(formatCurrency(category.monthlyLimit))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if category.isFixed {
                Text("Fixed")
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppTheme.accent.opacity(0.18))
                    .foregroundStyle(AppTheme.accent)
                    .clipShape(Capsule())
            }
        }
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = currencySymbol
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }
}

struct CategoryEditView: View {
    let category: BudgetCategory?
    let onSave: (BudgetCategory) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var iconName: String = "cart"
    @State private var monthlyLimit: String = ""
    @State private var isFixed: Bool = false
    @State private var colorHex: String? = nil
    
    // Common SF Symbols for categories
    private let iconOptions = [
        "cart", "house", "fork.knife", "bolt", "car", "gamecontroller",
        "ellipsis.circle", "heart", "book", "airplane", "gift", "creditcard",
        "dumbbell", "music.note", "tv", "wifi", "fuelpump", "bed.double"
    ]
    
    init(category: BudgetCategory?, onSave: @escaping (BudgetCategory) -> Void) {
        self.category = category
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Category name", text: $name)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.next)
                }
                
                Section("Icon") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(iconOptions, id: \.self) { icon in
                                Button {
                                    iconName = icon
                                } label: {
                                    Image(systemName: icon)
                                        .font(.title2)
                                        .foregroundStyle(iconName == icon ? AppTheme.accent : AppTheme.textSecondary)
                                        .frame(width: 44, height: 44)
                                        .background(iconName == icon ? AppTheme.accent.opacity(0.15) : AppTheme.glassFill)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                Section("Monthly Limit") {
                    TextField("0.00", text: $monthlyLimit)
                        .keyboardType(.decimalPad)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                }
                
                Section("Type") {
                    Toggle("Fixed Expense", isOn: $isFixed)
                }
            }
            .navigationTitle(category == nil ? "New Category" : "Edit Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveCategory()
                    }
                    .disabled(!isValid)
                }
            }
            .onAppear {
                if let category = category {
                    name = category.name
                    iconName = category.iconName
                    monthlyLimit = String(describing: category.monthlyLimit)
                    isFixed = category.isFixed
                    colorHex = category.colorHex
                }
            }
        }
    }
    
    private var isValid: Bool {
        !name.isEmpty && !monthlyLimit.isEmpty && Decimal(string: monthlyLimit) != nil
    }
    
    private func saveCategory() {
        guard let limit = Decimal(string: monthlyLimit) else { return }
        
        let categoryToSave: BudgetCategory
        if let existingCategory = category {
            existingCategory.name = name
            existingCategory.iconName = iconName
            existingCategory.monthlyLimit = limit
            existingCategory.isFixed = isFixed
            existingCategory.colorHex = colorHex
            categoryToSave = existingCategory
        } else {
            categoryToSave = BudgetCategory(
                name: name,
                iconName: iconName,
                monthlyLimit: limit,
                colorHex: colorHex,
                isFixed: isFixed
            )
        }
        
        onSave(categoryToSave)
        dismiss()
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: BudgetCategory.self, Transaction.self, configurations: config)
    
    let sampleCategory = BudgetCategory(name: "Groceries", iconName: "cart", monthlyLimit: Decimal(500))
    container.mainContext.insert(sampleCategory)
    
    return SettingsView(modelContext: container.mainContext)
        .modelContainer(container)
}

