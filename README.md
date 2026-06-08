# FinTrack

FinTrack is an iOS personal-finance app that combines **budget tracking** and a **worldwide income calculator** in one place. Set monthly limits per category, log expenses, see what's left for the month, and convert any pay rate (hourly through annual) into take-home pay — all stored **locally** on your device.

## Features

- **Onboarding** — Guided setup for income and initial budget categories.
- **Overview** — Dashboard with monthly remaining, planned vs. spent, category progress, and quick access to add transactions.
- **Transactions** — Record amounts, dates, notes, category, and optional recurring metadata.
- **Categories** — Custom names, SF Symbol icons, monthly limits, optional colors, and a flag for fixed bills (for example rent).
- **Earnings** — Configure main income (multiple amounts + frequency) plus additional income, with an estimated monthly total.
- **Income Calculator** — Locale-agnostic calculator that converts any pay rate (Hourly, Daily, Weekly, Bi-weekly, Semi-monthly, Monthly, Annual) into a full breakdown. Configurable hours/week, days/week, and working weeks/year. Optional user-supplied tax / contribution rate so it works in any country.
- **Settings** — Currency symbol, first day of the budget month, and full category management (add, edit, delete).
- **Account (optional)** — Simple sign-in UI backed by local storage (`UserDefaults`); core budgeting data uses **SwiftData**.

## Tech Stack

| Area | Technology |
|------|------------|
| UI | SwiftUI |
| Persistence | SwiftData (`BudgetCategory`, `Transaction`) |
| Concurrency | Swift `async` / `await` |
| Architecture | SwiftUI views + `@Observable` view models |
| Appearance | Light, airy palette via a shared `AppTheme` |

## Requirements

- **Xcode** (recent release that supports your chosen iOS SDK)
- **iOS** deployment target is set to **26.1** in the Xcode project; adjust `IPHONEOS_DEPLOYMENT_TARGET` in the project settings if you need to support older versions.

## Getting Started

1. Clone the repository.
2. Open `FinTrack.xcodeproj` in Xcode.
3. Select a simulator or a connected iPhone.
4. Build and run (**⌘R**).

## Project Structure

```
FinTrack/
├── FinTrackApp.swift           # App entry, SwiftData container
├── ContentView.swift           # Onboarding gate + tab shell (Overview / Calculator / Settings)
├── Models/                     # SwiftData models + budget helpers
│   ├── BudgetCategory.swift
│   ├── Transaction.swift
│   ├── MonthlyBudget.swift
│   └── Decimal+Extensions.swift
├── Views/                      # Screens
│   ├── DashboardView.swift
│   ├── AddTransactionView.swift
│   ├── CategoryDetailView.swift
│   ├── EarningsView.swift
│   ├── IncomeCalculatorView.swift
│   ├── SettingsView.swift
│   ├── OnboardingView.swift
│   └── LoginView.swift
├── ViewModels/                 # Presentation logic
└── Theme/
    └── AppTheme.swift          # Light palette, gradient background, shadows
```

## Internationalization

FinTrack is designed to be usable anywhere in the world:

- **Currency symbol** is user-configurable in Settings.
- **Number formatting** uses `Locale.current`, so grouping/decimal separators follow the device locale.
- **Income Calculator** never assumes a country's tax system — you enter your own combined deduction rate, so it works for any jurisdiction.
- **Pay schedules** are user-configurable (hours/week, days/week, working weeks/year) instead of being hard-coded to a single region's norms.

## Data & Privacy

Budget categories and transactions are persisted with **SwiftData** on device. There is no bundled cloud sync in this repository; behavior matches a local-first finance tracker.

---

Created by Pranav Sharma. Bundle identifier in the project: `M2R-Technologies.FinTrack`.
