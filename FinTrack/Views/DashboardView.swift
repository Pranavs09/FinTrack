//
//  DashboardView.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DashboardViewModel
    @State private var showingAddTransaction = false
    @State private var selectedCategory: BudgetCategory?
    @State private var showingEarnings = false
    
    init(modelContext: ModelContext) {
        _viewModel = State(initialValue: DashboardViewModel(modelContext: modelContext))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    earningsCard
                    budgetOverviewCard
                    if viewModel.categories.isEmpty {
                        emptyStateView
                    } else {
                        categoriesList
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .financeScreenBackground()
            .navigationTitle("Overview")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppTheme.cardBackground.opacity(0.88), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        selectedCategory = nil
                        showingAddTransaction = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(AppTheme.accent)
                    }
                }
            }
            .sheet(isPresented: $showingAddTransaction) {
                AddTransactionView(
                    categories: viewModel.categories,
                    preselectedCategory: selectedCategory,
                    onSave: { transaction in
                        viewModel.saveTransaction(transaction)
                        showingAddTransaction = false
                    }
                )
                .transaction { transaction in
                    transaction.animation = .easeInOut(duration: 0.2)
                }
            }
            .sheet(isPresented: $showingEarnings) {
                EarningsView(
                    incomeAmount: viewModel.incomeAmount,
                    incomeFrequency: viewModel.incomeFrequency,
                    additionalIncome: viewModel.additionalIncome,
                    onSave: { amount, frequency, additional in
                        viewModel.incomeAmount = amount
                        viewModel.incomeFrequency = frequency
                        viewModel.additionalIncome = additional
                        viewModel.loadIncomeData()
                    }
                )
                .transaction { transaction in
                    transaction.animation = nil
                }
            }
            .onAppear {
                viewModel.loadData()
            }
        }
    }
    
    // MARK: - Earnings Card
    
    private var earningsCard: some View {
        Button {
            showingEarnings = true
        } label: {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Monthly income")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.textSecondary)
                    Text(formatCurrency(viewModel.totalMonthlyIncome()))
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.gold)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right.circle.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.accent.opacity(0.9))
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppTheme.glassFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AppTheme.cardBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Budget Overview Card
    
    private var budgetOverviewCard: some View {
        let budget = viewModel.currentMonthBudget()
        let progress = budget.totalPlanned > 0 
            ? Double(truncating: budget.totalSpent as NSDecimalNumber) / Double(truncating: budget.totalPlanned as NSDecimalNumber)
            : 0.0
        
        return VStack(alignment: .leading, spacing: 16) {
            Text("Remaining this month")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)
            
            Text(formatCurrency(budget.remaining))
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(budget.remaining >= 0 ? AppTheme.positive : AppTheme.danger)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Planned")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textTertiary)
                    Text(formatCurrency(budget.totalPlanned))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Spent")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textTertiary)
                    Text(formatCurrency(budget.totalSpent))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                }
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppTheme.trackFill)
                        .frame(height: 8)
                    
                    Capsule()
                        .fill(AppTheme.progressFill(overBudget: progress > 1.0))
                        .frame(width: geometry.size.width * min(1.0, progress), height: 8)
                }
            }
            .frame(height: 8)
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
    
    // MARK: - Categories List
    
    private var categoriesList: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Categories")
                .font(.title3.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)
                .padding(.horizontal, 2)
            
            ForEach(viewModel.categories) { category in
                NavigationLink(destination: CategoryDetailView(category: category)) {
                    CategoryCard(
                        category: category,
                        spent: viewModel.spentForCategory(category),
                        currencySymbol: getCurrencySymbol()
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 14) {
            Image(systemName: "square.stack.3d.up.slash")
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.textTertiary)
            Text("No categories yet")
                .font(.title3.weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)
            Text("Add categories in Settings to start tracking spending against your plan.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.glassFill)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(AppTheme.cardBorder, lineWidth: 1)
                )
        )
        .padding(.vertical, 8)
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

struct CategoryCard: View {
    let category: BudgetCategory
    let spent: Decimal
    let currencySymbol: String
    
    private var remaining: Decimal {
        max(Decimal(0), category.monthlyLimit - spent)
    }
    
    private var progress: Double {
        guard category.monthlyLimit > 0 else { return 0.0 }
        return min(1.0, Double(truncating: spent as NSDecimalNumber) / Double(truncating: category.monthlyLimit as NSDecimalNumber))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(AppTheme.accent.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: category.iconName)
                        .font(.title3)
                        .foregroundStyle(AppTheme.accent)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(category.name)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                    Text("\(formatCurrency(spent)) of \(formatCurrency(category.monthlyLimit))")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                
                Spacer(minLength: 8)
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatCurrency(remaining))
                        .font(.headline)
                        .foregroundStyle(remaining >= 0 ? AppTheme.positive : AppTheme.danger)
                    Text("left")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.textTertiary)
                }
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppTheme.trackFill)
                        .frame(height: 6)
                    Capsule()
                        .fill(AppTheme.progressFill(overBudget: progress > 1.0))
                        .frame(width: geometry.size.width * min(1.0, progress), height: 6)
                }
            }
            .frame(height: 6)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(AppTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.22), radius: 10, x: 0, y: 4)
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = currencySymbol
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: BudgetCategory.self, Transaction.self, configurations: config)
    
    // Add sample data
    let sampleCategory = BudgetCategory(name: "Groceries", iconName: "cart", monthlyLimit: Decimal(500))
    container.mainContext.insert(sampleCategory)
    
    return DashboardView(modelContext: container.mainContext)
}

