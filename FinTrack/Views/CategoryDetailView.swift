//
//  CategoryDetailView.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import SwiftUI
import SwiftData

struct CategoryDetailView: View {
    let category: BudgetCategory
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: CategoryDetailViewModel?
    @State private var showingAddTransaction = false
    
    init(category: BudgetCategory) {
        self.category = category
    }
    
    var body: some View {
        Group {
            if let viewModel = viewModel {
                List {
                    Section {
                        headerCard(viewModel: viewModel)
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 12, trailing: 16))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    
                    if viewModel.transactions.isEmpty {
                        Section {
                            emptyStateView
                                .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        }
                    } else {
                        Section {
                            ForEach(viewModel.transactions) { transaction in
                                TransactionRow(transaction: transaction, currencySymbol: getCurrencySymbol())
                                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        Button(role: .destructive) {
                                            viewModel.deleteTransaction(transaction)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        } header: {
                            Text("Transactions")
                                .font(.title3.weight(.bold))
                                .foregroundStyle(AppTheme.textPrimary)
                                .textCase(nil)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .listRowInsets(EdgeInsets())
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .financeScreenBackground()
                .navigationTitle(category.name)
                .navigationBarTitleDisplayMode(.large)
                .toolbarBackground(AppTheme.cardBackground.opacity(0.88), for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbarColorScheme(.dark, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            showingAddTransaction = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                                .foregroundStyle(AppTheme.accent)
                        }
                    }
                }
                .sheet(isPresented: $showingAddTransaction) {
                    AddTransactionView(
                        categories: [category],
                        preselectedCategory: category,
                        onSave: { transaction in
                            viewModel.saveTransaction(transaction)
                            showingAddTransaction = false
                        }
                    )
                    .transaction { transaction in
                        transaction.animation = .easeInOut(duration: 0.2)
                    }
                }
            } else {
                ProgressView()
                    .navigationTitle(category.name)
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = CategoryDetailViewModel(category: category, modelContext: modelContext)
            }
        }
    }
    
    // MARK: - Header Card
    
    private func headerCard(viewModel: CategoryDetailViewModel) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AppTheme.accent.opacity(0.15))
                        .frame(width: 52, height: 52)
                    Image(systemName: category.iconName)
                        .font(.system(size: 26))
                        .foregroundStyle(AppTheme.accent)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(category.name)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text(category.isFixed ? "Fixed expense" : "Variable expense")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.textSecondary)
                }
                
                Spacer()
            }
            
            Divider()
                .background(AppTheme.cardBorder)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Remaining")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textTertiary)
                    Text(formatCurrency(viewModel.remaining))
                        .font(.title2.weight(.bold))
                        .foregroundStyle(viewModel.remaining >= 0 ? AppTheme.positive : AppTheme.danger)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Limit")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textTertiary)
                    Text(formatCurrency(category.monthlyLimit))
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AppTheme.textPrimary)
                }
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppTheme.trackFill)
                        .frame(height: 10)
                    Capsule()
                        .fill(AppTheme.progressFill(overBudget: viewModel.progress > 1.0))
                        .frame(width: geometry.size.width * min(1.0, viewModel.progress), height: 10)
                }
            }
            .frame(height: 10)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.28), radius: 14, x: 0, y: 6)
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 14) {
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 44))
                .foregroundStyle(AppTheme.textTertiary)
            Text("No transactions yet")
                .font(.title3.weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)
            Text("Tap + to add a transaction for this category.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 28)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.glassFill)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(AppTheme.cardBorder, lineWidth: 1)
                )
        )
    }
    
    // MARK: - Helpers
    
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

struct TransactionRow: View {
    let transaction: Transaction
    let currencySymbol: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(formatCurrency(transaction.amount))
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
                
                if let note = transaction.note, !note.isEmpty {
                    Text(note)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                        .lineLimit(2)
                }
                
                HStack(spacing: 8) {
                    Text(formatDate(transaction.date))
                        .font(.caption)
                        .foregroundStyle(AppTheme.textTertiary)
                    
                    if transaction.isRecurring {
                        Image(systemName: "arrow.clockwise")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.textTertiary)
                        
                        if let interval = transaction.recurringInterval {
                            Text(interval.capitalized)
                                .font(.caption2)
                                .foregroundStyle(AppTheme.textTertiary)
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(AppTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = currencySymbol
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: BudgetCategory.self, Transaction.self, configurations: config)
    
    let sampleCategory = BudgetCategory(name: "Groceries", iconName: "cart", monthlyLimit: Decimal(500))
    container.mainContext.insert(sampleCategory)
    
    return NavigationStack {
        CategoryDetailView(category: sampleCategory)
    }
    .modelContainer(container)
}

