//
//  OnboardingView.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = OnboardingViewModel()
    @Binding var hasCompletedOnboarding: Bool
    @State private var dragOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            AppTheme.backgroundGradient
                .ignoresSafeArea()
            RadialGradient(
                colors: [AppTheme.accent.opacity(0.12), Color.clear],
                center: .topLeading,
                startRadius: 10,
                endRadius: 380
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    ForEach(1...3, id: \.self) { step in
                        Capsule()
                            .fill(step <= viewModel.currentStep ? AppTheme.accent : AppTheme.trackFill)
                            .frame(width: step == viewModel.currentStep ? 28 : 10, height: 10)
                            .animation(.spring(response: 0.35, dampingFraction: 0.75), value: viewModel.currentStep)
                    }
                }
                .padding(.top, 36)
                .padding(.bottom, 24)
            
            // Step content with swipe gesture
            Group {
                switch viewModel.currentStep {
                case 1:
                    welcomeStep
                case 2:
                    incomeStep
                case 3:
                    categoriesStep
                default:
                    welcomeStep
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .offset(x: dragOffset)
            .gesture(
                DragGesture(minimumDistance: 20)
                    .onChanged { value in
                        // Only apply horizontal drag if the gesture is primarily horizontal
                        let horizontalMovement = abs(value.translation.width)
                        let verticalMovement = abs(value.translation.height)
                        
                        // Only apply drag if horizontal movement is greater than vertical
                        if horizontalMovement > verticalMovement {
                            dragOffset = value.translation.width
                        }
                    }
                    .onEnded { value in
                        let swipeThreshold: CGFloat = 100
                        let horizontalMovement = abs(value.translation.width)
                        let verticalMovement = abs(value.translation.height)
                        let velocity = value.predictedEndTranslation.width - value.translation.width
                        
                        // Only process swipe if it's primarily horizontal
                        guard horizontalMovement > verticalMovement else {
                            withAnimation(.spring(response: 0.15, dampingFraction: 0.7)) {
                                dragOffset = 0
                            }
                            return
                        }
                        
                        // Swipe left (forward) - go to next step
                        if value.translation.width < -swipeThreshold || velocity < -500 {
                            if viewModel.currentStep < 3 {
                                withAnimation(.spring(response: 0.15, dampingFraction: 0.7)) {
                                    viewModel.nextStep()
                                    dragOffset = 0
                                }
                            } else {
                                // Bounce back if on last step
                                withAnimation(.spring(response: 0.15, dampingFraction: 0.7)) {
                                    dragOffset = 0
                                }
                            }
                        }
                        // Swipe right (backward) - go to previous step
                        else if value.translation.width > swipeThreshold || velocity > 500 {
                            if viewModel.currentStep > 1 {
                                withAnimation(.spring(response: 0.15, dampingFraction: 0.7)) {
                                    viewModel.previousStep()
                                    dragOffset = 0
                                }
                            } else {
                                // Bounce back if on first step
                                withAnimation(.spring(response: 0.15, dampingFraction: 0.7)) {
                                    dragOffset = 0
                                }
                            }
                        }
                        // Not enough swipe - bounce back
                        else {
                            withAnimation(.spring(response: 0.15, dampingFraction: 0.7)) {
                                dragOffset = 0
                            }
                        }
                    }
            )
            
            // Navigation buttons
            HStack {
                if viewModel.currentStep > 1 {
                    Button("Back") {
                        viewModel.previousStep()
                    }
                    .foregroundStyle(AppTheme.textSecondary)
                }
                
                Spacer()
                
                Button(viewModel.currentStep == 3 ? "Get Started" : "Continue") {
                    if viewModel.currentStep == 3 {
                        viewModel.completeOnboarding(modelContext: modelContext)
                        hasCompletedOnboarding = true
                    } else {
                        viewModel.nextStep()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.accent)
                .disabled(viewModel.currentStep == 3 && viewModel.selectedCategories.isEmpty)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
            }
        }
    }
    
    // MARK: - Step Views
    
    private var welcomeStep: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(AppTheme.accent.opacity(0.15))
                    .frame(width: 120, height: 120)
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 56))
                    .foregroundStyle(AppTheme.accent)
            }
            
            Text("Welcome to FinTrack")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)
            
            Text("Take control of your monthly budget. Track spending, organize categories, and see what is left at a glance.")
                .font(.body)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
    }
    
    private var incomeStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(AppTheme.gold)
            
            Text("Income")
                .font(.title2.weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)
            
            Text("How often you get paid helps us estimate your monthly cash flow.")
                .font(.body)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            
            Picker("Income Frequency", selection: $viewModel.incomeFrequency) {
                Text("Weekly").tag("weekly")
                Text("Bi-weekly").tag("bi-weekly")
                Text("Semi-monthly").tag("semi-monthly")
                Text("Monthly").tag("monthly")
            }
            .pickerStyle(.segmented)
            .tint(AppTheme.accent)
            .padding(.horizontal, 24)
            .padding(.top, 12)
        }
    }
    
    private var categoriesStep: some View {
        VStack(spacing: 24) {
            Text("Select categories")
                .font(.title2.weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)
            
            Text("Pick the areas you want to track. You can change these anytime in Settings.")
                .font(.body)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(viewModel.defaultCategories, id: \.name) { category in
                        CategoryToggleRow(
                            name: category.name,
                            icon: category.icon,
                            isSelected: viewModel.selectedCategories.contains(category.name)
                        ) {
                            if viewModel.selectedCategories.contains(category.name) {
                                viewModel.selectedCategories.remove(category.name)
                            } else {
                                viewModel.selectedCategories.insert(category.name)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

struct CategoryToggleRow: View {
    let name: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(isSelected ? AppTheme.textPrimary : AppTheme.accent)
                    .frame(width: 40)
                
                Text(name)
                    .font(.body.weight(.medium))
                    .foregroundStyle(isSelected ? AppTheme.textPrimary : AppTheme.textPrimary.opacity(0.92))
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? AppTheme.textPrimary : AppTheme.textTertiary)
            }
            .padding(14)
            .background(isSelected ? AppTheme.accent : AppTheme.glassFill)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? Color.clear : AppTheme.cardBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
        .modelContainer(for: [BudgetCategory.self, Transaction.self], inMemory: true)
}

