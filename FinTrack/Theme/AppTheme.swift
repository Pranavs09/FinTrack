//
//  AppTheme.swift
//  FinTrack
//

import SwiftUI

enum AppTheme {
    // MARK: Canvas (deep navy — typical fintech)
    static let backgroundTop = Color(red: 0.05, green: 0.07, blue: 0.12)
    static let backgroundMid = Color(red: 0.07, green: 0.09, blue: 0.15)
    static let backgroundBottom = Color(red: 0.04, green: 0.05, blue: 0.10)

    /// Primary UI accent — emerald (growth / money-positive)
    static let accent = Color(red: 0.18, green: 0.78, blue: 0.56)
    /// Secondary highlight — soft gold for totals & emphasis
    static let gold = Color(red: 0.90, green: 0.75, blue: 0.38)

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.65)
    static let textTertiary = Color.white.opacity(0.42)

    static let positive = Color(red: 0.42, green: 0.92, blue: 0.68)
    static let danger = Color(red: 1.0, green: 0.38, blue: 0.42)
    static let warning = Color(red: 1.0, green: 0.76, blue: 0.30)

    static let cardBackground = Color(red: 0.11, green: 0.13, blue: 0.20)
    static let cardBorder = Color.white.opacity(0.09)
    static let glassFill = Color.white.opacity(0.07)
    static let trackFill = Color.white.opacity(0.12)

    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [backgroundTop, backgroundMid, backgroundBottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func progressFill(overBudget: Bool) -> Color {
        overBudget ? danger : accent
    }
}

struct FinanceScreenBackground: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            AppTheme.backgroundGradient
                .ignoresSafeArea()

            RadialGradient(
                colors: [AppTheme.accent.opacity(0.12), Color.clear],
                center: .topLeading,
                startRadius: 10,
                endRadius: 420
            )
            .ignoresSafeArea()

            content
        }
    }
}

extension View {
    func financeScreenBackground() -> some View {
        modifier(FinanceScreenBackground())
    }
}
