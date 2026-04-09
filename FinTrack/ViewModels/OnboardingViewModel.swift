//
//  OnboardingViewModel.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import Foundation
import SwiftData

/// View model for managing onboarding flow and initial setup
@Observable
final class OnboardingViewModel {
    var currentStep: Int = 1
    var monthlyIncome: String = ""
    var incomeFrequency: String = "monthly" // weekly, bi-weekly, semi-monthly, monthly
    var selectedCategories: Set<String> = []
    
    // Default categories to offer during onboarding
    let defaultCategories: [(name: String, icon: String, isFixed: Bool)] = [
        ("Groceries", "cart", false),
        ("Rent", "house", true),
        ("Eating Out", "fork.knife", false),
        ("Utilities", "bolt", true),
        ("Transport", "car", false),
        ("Fun", "gamecontroller", false),
        ("Other", "ellipsis.circle", false)
    ]
    
    /// Complete onboarding by creating initial categories
    func completeOnboarding(modelContext: ModelContext) {
        // Create BudgetCategory objects for selected categories
        for categoryInfo in defaultCategories where selectedCategories.contains(categoryInfo.name) {
            let category = BudgetCategory(
                name: categoryInfo.name,
                iconName: categoryInfo.icon,
                monthlyLimit: Decimal(0), // User can set limits later in settings
                isFixed: categoryInfo.isFixed
            )
            modelContext.insert(category)
        }
        
        // Save income frequency from onboarding
        UserDefaults.standard.set(incomeFrequency, forKey: "incomeFrequency")
        
        // Mark onboarding as complete (we'll use UserDefaults for this)
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        
        // Save the context
        try? modelContext.save()
    }
    
    /// Check if onboarding has been completed
    static func hasCompletedOnboarding() -> Bool {
        UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }
    
    /// Move to next step
    func nextStep() {
        if currentStep < 3 {
            currentStep += 1
        }
    }
    
    /// Move to previous step
    func previousStep() {
        if currentStep > 1 {
            currentStep -= 1
        }
    }
}

