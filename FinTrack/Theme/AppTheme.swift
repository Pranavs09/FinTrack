//
//  AppTheme.swift
//  FinTrack
//

import SwiftUI

enum AppTheme {
    // MARK: Canvas (light, airy fintech palette)
    static let backgroundTop = Color(red: 0.97, green: 0.98, blue: 0.99)
    static let backgroundMid = Color(red: 0.94, green: 0.96, blue: 0.98)
    static let backgroundBottom = Color(red: 0.91, green: 0.94, blue: 0.97)

    /// Primary UI accent — emerald (growth / money-positive), tuned for light surfaces
    static let accent = Color(red: 0.10, green: 0.62, blue: 0.42)
    /// Secondary highlight — warm amber for totals & emphasis
    static let gold = Color(red: 0.78, green: 0.55, blue: 0.16)

    // Text (deep slate ink on light surfaces)
    static let textPrimary = Color(red: 0.10, green: 0.13, blue: 0.20)
    static let textSecondary = Color(red: 0.10, green: 0.13, blue: 0.20).opacity(0.66)
    static let textTertiary = Color(red: 0.10, green: 0.13, blue: 0.20).opacity(0.42)

    static let positive = Color(red: 0.16, green: 0.62, blue: 0.40)
    static let danger = Color(red: 0.86, green: 0.24, blue: 0.30)
    static let warning = Color(red: 0.93, green: 0.62, blue: 0.18)

    static let cardBackground = Color.white
    static let cardBorder = Color(red: 0.10, green: 0.13, blue: 0.20).opacity(0.08)
    static let glassFill = Color(red: 0.10, green: 0.13, blue: 0.20).opacity(0.04)
    static let trackFill = Color(red: 0.10, green: 0.13, blue: 0.20).opacity(0.10)

    /// Soft shadow tuned for white cards on a light canvas
    static let cardShadow = Color(red: 0.10, green: 0.13, blue: 0.20).opacity(0.10)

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
                colors: [AppTheme.accent.opacity(0.10), Color.clear],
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
