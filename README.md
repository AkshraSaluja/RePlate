//
//  README.md
//  RePlate
//
//  Created by Student on 26/02/26.
//
# 🍽️ RePlate
### Smart food planning, zero waste.

RePlate is a fully offline SwiftUI iOS app that helps event planners and caterers **estimate food needs, reduce surplus waste, and understand their environmental impact** — all without any internet connection or AI APIs.

---

## 📱 App Overview

Food waste at events is a significant and often overlooked problem. RePlate gives organisers a simple, intelligent tool to plan the right number of plates, manage leftovers safely, and see the real-world impact of their decisions.

---

## ✨ Features

### 1. 📅 Event Planner
Enter your event details and instantly get a full breakdown:
- **Expected Guests** — how many people you're serving
- **Plates Prepared** — how many you're making
- **Price Per Plate** — your cost per serving

**Calculated automatically:**

| Metric | Description |
|---|---|
| Total Revenue Potential | Plates × Price |
| Expected Consumption | min(Guests, Plates) |
| Surplus Plates | Plates − Guests |
| Waste Cost | Surplus × Price |
| Waste % | Surplus ÷ Plates × 100 |

A **side-by-side comparison** shows your current plan vs an optimised plan (+5% buffer), including money saved and waste reduced.

---

### 2. ✨ Optimize View
Animated cards compare your current vs optimised plan across:
- Plates prepared
- Surplus plates
- Waste cost

Animated progress bars visualise your before/after waste percentage in real time.

---

### 3. 🍱 Surplus Manager
Enter what's left after your event and RePlate classifies it using an **offline rule-based safety engine (FoodFateEngine)**:

| Fate | Condition |
|---|---|
| ✅ Safe to Distribute | Food is safe, surplus < 10 → local share |
| 🏢 Bulk Donate | Food is safe, surplus > 50 → food bank |
| 🤝 Controlled Sharing | Safe but time-sensitive |
| 🥗 Repurpose | Raw ingredients → transform into new dish |
| ♻️ Compost | Food has exceeded safe holding time |

Safety is determined by **food type × storage method × hours since cooked** — fully offline, no internet needed.

---

### 4. 🌿 Impact Calculator
Converts surplus plates into real environmental numbers:

| Metric | Formula |
|---|---|
| CO₂ Impact | Surplus plates × 1.25 kg CO₂ |
| Water Wasted | Surplus plates × 200 L |
| Meals Lost | Surplus plates × 1 meal |

Also shows how much CO₂, water, and meals would be **saved** by following the optimised plan.

---

## 🏗️ Architecture

RePlate follows **MVVM architecture** with clean separation of concerns:

```
RePlate/
├── MyApp.swift              @main entry point
├── Models.swift             EventPlan, SurplusInput, ImpactMetrics, enums
├── EventViewModel.swift     ObservableObject — all state & actions
├── DesignSystem.swift       RP color tokens, shared components
├── FoodFateEngine.swift     Offline rule-based food safety classifier
├── ImpactCalculator.swift   CO₂ / water / meals formulas
├── ContentView.swift        TabView shell + ImpactView + navigation
├── PlanView.swift           Plan tab — inputs, comparison, waste indicator
├── OptimizeView.swift       Optimize tab — animated compare cards
└── SurplusView.swift        Surplus tab — food assessment & result card
```

---

## 🎨 Design System

RePlate uses a custom **dual-mode design system** (`DesignSystem.swift`):

- 🌑 **Dark mode** — deep charcoal `#0e0f11` + warm amber `#f59e0b` accents
- ☀️ **Light mode** — warm cream `#f7f4ef` + rich amber `#d97706` accents
- Live **Dark/Light toggle** in the top bar
- Glassmorphism top bar & tab bar using `.ultraThinMaterial`
- Spring animations with staggered entrance effects
- Live date badge showing today's date on the Plan screen

---

## ⚙️ Technical Details

| Property | Value |
|---|---|
| Platform | iOS 16+ |
| Framework | SwiftUI |
| Architecture | MVVM |
| Networking | None — fully offline |
| External Dependencies | Zero |
| Swift Tools Version | 5.9 |

---

## 🚀 How to Run

### Swift Playgrounds (iPad / Mac)
1. Open the `.swiftpm` package directly in **Swift Playgrounds 4+**
2. Tap **Run ▶️**

### Xcode
1. Open the `RePlate` project in Xcode
2. Select an iPhone simulator or your device
3. Press **⌘R** to build and run

---

## 👤 About

Built with SwiftUI · Fully offline · No external dependencies · Zero waste starts with smart planning.

---

*RePlate — because every plate counts.*
