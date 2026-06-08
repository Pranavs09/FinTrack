//
//  IncomeCalculatorView.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2026-06-08.
//

import SwiftUI

struct IncomeCalculatorView: View {
    enum PayPeriod: String, CaseIterable, Identifiable {
        case hourly
        case daily
        case weekly
        case biWeekly
        case semiMonthly
        case monthly
        case annual

        var id: String { rawValue }

        var label: String {
            switch self {
            case .hourly: return "Hourly"
            case .daily: return "Daily"
            case .weekly: return "Weekly"
            case .biWeekly: return "Bi-weekly"
            case .semiMonthly: return "Semi-monthly"
            case .monthly: return "Monthly"
            case .annual: return "Annual"
            }
        }

        var shortLabel: String {
            switch self {
            case .hourly: return "Hour"
            case .daily: return "Day"
            case .weekly: return "Week"
            case .biWeekly: return "2 Weeks"
            case .semiMonthly: return "Semi-month"
            case .monthly: return "Month"
            case .annual: return "Year"
            }
        }
    }

    @State private var amountText: String = ""
    @State private var inputPeriod: PayPeriod = .monthly
    @State private var hoursPerWeekText: String = "40"
    @State private var daysPerWeekText: String = "5"
    @State private var weeksPerYearText: String = "52"
    @State private var includeTax: Bool = false
    @State private var taxRateText: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    inputCard
                    if inputPeriod == .hourly || inputPeriod == .daily {
                        workScheduleCard
                    }
                    taxCard
                    resultsCard
                }
                .padding(16)
            }
            .financeScreenBackground()
            .navigationTitle("Income Calculator")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppTheme.cardBackground.opacity(0.88), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
            .scrollDismissesKeyboard(.interactively)
        }
    }

    // MARK: - Input Card

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your pay")
                .font(.title2.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)

            VStack(alignment: .leading, spacing: 8) {
                Text("Amount")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)

                HStack(spacing: 8) {
                    Text(currencySymbol)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(AppTheme.gold)
                    TextField("0", text: $amountText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Pay period")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)

                Picker("Pay period", selection: $inputPeriod) {
                    ForEach(PayPeriod.allCases) { period in
                        Text(period.label).tag(period)
                    }
                }
                .pickerStyle(.menu)
                .tint(AppTheme.accent)
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.glassFill)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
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

    // MARK: - Work Schedule Card

    private var workScheduleCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Work schedule")
                .font(.title2.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)

            if inputPeriod == .hourly {
                labeledField(title: "Hours per week", text: $hoursPerWeekText, placeholder: "40")
            }

            if inputPeriod == .daily {
                labeledField(title: "Days per week", text: $daysPerWeekText, placeholder: "5")
            }

            labeledField(title: "Working weeks per year", text: $weeksPerYearText, placeholder: "52")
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

    private func labeledField(title: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)
            TextField(placeholder, text: text)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
    }

    // MARK: - Tax Card

    private var taxCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Toggle(isOn: $includeTax) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Estimate take-home pay")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text("Deduct a tax / contribution rate")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textTertiary)
                }
            }
            .tint(AppTheme.accent)

            if includeTax {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Combined rate (%)")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.textSecondary)
                    HStack(spacing: 8) {
                        TextField("0", text: $taxRateText)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        Text("%")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    Text("Use the rate that fits your country's income tax, social contributions or other deductions.")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.textTertiary)
                }
            }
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

    // MARK: - Results Card

    private var resultsCard: some View {
        let annual = annualGross()
        let net = annual * (Decimal(1) - effectiveTaxRate())

        return VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(includeTax ? "Estimated take-home" : "Estimated gross income")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)
                Text(formatCurrency(includeTax ? net : annual))
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.gold)
                Text("per year")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textTertiary)
            }

            Divider().background(AppTheme.cardBorder)

            VStack(spacing: 12) {
                ForEach(PayPeriod.allCases) { period in
                    breakdownRow(for: period, annual: annual)
                }
            }

            if includeTax, parsedTaxRate() > 0 {
                Divider().background(AppTheme.cardBorder)
                HStack {
                    Text("Effective deduction")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textTertiary)
                    Spacer()
                    Text(formatCurrency(annual - net) + " / year")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.danger)
                }
            }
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
        .shadow(color: AppTheme.cardShadow, radius: 14, x: 0, y: 6)
    }

    private func breakdownRow(for period: PayPeriod, annual: Decimal) -> some View {
        let gross = grossAmount(for: period, annual: annual)
        let netValue = gross * (Decimal(1) - effectiveTaxRate())
        let isInput = period == inputPeriod

        return HStack(alignment: .firstTextBaseline) {
            Text(period.shortLabel)
                .font(.subheadline.weight(isInput ? .bold : .medium))
                .foregroundStyle(isInput ? AppTheme.accent : AppTheme.textSecondary)
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(formatCurrency(includeTax ? netValue : gross))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                if includeTax, parsedTaxRate() > 0 {
                    Text("gross \(formatCurrency(gross))")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.textTertiary)
                }
            }
        }
    }

    // MARK: - Calculations

    private func annualGross() -> Decimal {
        guard let amount = Decimal(string: amountText), amount > 0 else { return 0 }
        let weeksPerYear = positiveDecimal(weeksPerYearText, fallback: 52)

        switch inputPeriod {
        case .hourly:
            let hpw = positiveDecimal(hoursPerWeekText, fallback: 40)
            return amount * hpw * weeksPerYear
        case .daily:
            let dpw = positiveDecimal(daysPerWeekText, fallback: 5)
            return amount * dpw * weeksPerYear
        case .weekly:
            return amount * Decimal(52)
        case .biWeekly:
            return amount * Decimal(26)
        case .semiMonthly:
            return amount * Decimal(24)
        case .monthly:
            return amount * Decimal(12)
        case .annual:
            return amount
        }
    }

    private func grossAmount(for period: PayPeriod, annual: Decimal) -> Decimal {
        guard annual > 0 else { return 0 }
        let weeksPerYear = positiveDecimal(weeksPerYearText, fallback: 52)
        let weekly = weeksPerYear > 0 ? annual / weeksPerYear : 0

        switch period {
        case .hourly:
            let hpw = positiveDecimal(hoursPerWeekText, fallback: 40)
            return hpw > 0 ? weekly / hpw : 0
        case .daily:
            let dpw = positiveDecimal(daysPerWeekText, fallback: 5)
            return dpw > 0 ? weekly / dpw : 0
        case .weekly:
            return annual / Decimal(52)
        case .biWeekly:
            return annual / Decimal(26)
        case .semiMonthly:
            return annual / Decimal(24)
        case .monthly:
            return annual / Decimal(12)
        case .annual:
            return annual
        }
    }

    private func parsedTaxRate() -> Decimal {
        guard includeTax, let rate = Decimal(string: taxRateText) else { return 0 }
        if rate < 0 { return 0 }
        if rate > 100 { return Decimal(100) }
        return rate
    }

    private func effectiveTaxRate() -> Decimal {
        parsedTaxRate() / Decimal(100)
    }

    private func positiveDecimal(_ text: String, fallback: Decimal) -> Decimal {
        guard let value = Decimal(string: text), value > 0 else { return fallback }
        return value
    }

    // MARK: - Formatting

    private var currencySymbol: String {
        UserDefaults.standard.string(forKey: "currencySymbol") ?? "$"
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        formatter.currencySymbol = currencySymbol
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: amount as NSDecimalNumber) ?? "\(currencySymbol)0.00"
    }
}

#Preview {
    IncomeCalculatorView()
}
