import SwiftUI
struct PlanView: View {
    @ObservedObject var viewModel: EventViewModel

    private var dark: Bool { viewModel.isDark }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Event Planner")
                            .font(.system(size: 26, weight: .heavy, design: .rounded))
                            .foregroundColor(RP.text(dark))
                        Text("Plan your plates, cut your waste")
                            .font(.system(size: 13))
                            .foregroundColor(RP.muted(dark))
                    }
                    Spacer()
                    VStack(spacing: 0) {
                        Text(Date().formatted(.dateTime.month(.abbreviated)).uppercased())
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 3)
                            .background(RP.coral(dark))
                        Text(Date().formatted(.dateTime.day()))
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .foregroundColor(RP.text(dark))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                            .background(RP.surface(dark))
                    }
                    .frame(width: 44)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(RP.border(dark), lineWidth: 1.5)
                    )
                    .shadow(color: RP.coral(dark).opacity(0.2), radius: 8, x: 0, y: 3)
                }
                .padding(.top, 20)
                
                
                RPCard(dark: dark) {
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            RPFieldLabel(icon: "person.3.fill", text: "Expected Guests", color: RP.amber(dark))
                            RPTextInput(placeholder: "e.g. 200", text: $viewModel.guestsText, dark: dark)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            RPFieldLabel(icon: "fork.knife", text: "Plates Prepared", color: RP.coral(dark))
                            RPTextInput(placeholder: "e.g. 240", text: $viewModel.platesText, dark: dark)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            RPFieldLabel(icon: "dollarsign.circle.fill", text: "Price Per Plate (USD)", color: RP.green(dark))
                            RPTextInput(
                                placeholder: "e.g. 12.50",
                                text: $viewModel.priceText,
                                keyboardType: .decimalPad,
                                dark: dark
                            )
                        }
                        
                        RPPrimaryButton(
                            title: "Calculate Plan",
                            icon: "chart.bar.fill",
                            disabled: viewModel.guestsText.isEmpty || viewModel.platesText.isEmpty || viewModel.priceText.isEmpty,
                            action: viewModel.updatePlan
                        )
                    }
                }
                if viewModel.isPlanValid {
                    // Revenue strip
                    RPCard(dark: dark) {
                        RPMetricTriple(
                            items: [
                                ("Revenue Potential", "$\(String(format: "%.2f", viewModel.plan.totalRevenuePotential))", RP.teal(dark)),
                                ("Plates Consumed",   "\(viewModel.plan.expectedConsumption)",                             RP.green(dark)),
                                ("Waste Cost",        "$\(String(format: "%.2f", viewModel.plan.wasteCost))",              RP.coral(dark)),
                            ],
                            dark: dark
                        )
                    }
                    sectionLabel("Plan Comparison")
                    
                    HStack(alignment: .top, spacing: 12) {
                        planCompareCard(
                            title:   "Current Plan",
                            sub:     "As entered",
                            emoji:   "📄",
                            accent:  RP.coral(dark),
                            rows: [
                                ("Total Plates",   "\(viewModel.plan.platesPrepared)",                             RP.text(dark)),
                                ("Surplus",        "\(viewModel.plan.surplusPlates)",                              viewModel.plan.surplusPlates > 0 ? RP.coral(dark) : RP.green(dark)),
                                ("Waste Cost",     "$\(String(format: "%.2f", viewModel.plan.wasteCost))",         RP.coral(dark)),
                                ("Waste %",        String(format: "%.1f%%", viewModel.plan.wastePercentage),       RP.wasteColor(dark, pct: viewModel.plan.wastePercentage)),
                            ]
                        )
                        planCompareCard(
                            title:   "Optimized",
                            sub:     "+5% buffer",
                            emoji:   "✨",
                            accent:  RP.green(dark),
                            rows: [
                                ("Suggested",      "\(viewModel.plan.optimizedPlates)",                                RP.text(dark)),
                                ("Surplus",        "\(viewModel.plan.optimizedSurplus)",                               RP.green(dark)),
                                ("Saved",          "$\(String(format: "%.2f", viewModel.plan.optimizedSavings))",      RP.green(dark)),
                                ("Reduced",        String(format: "%.1f%%", viewModel.plan.wasteReductionPercentage),  RP.teal(dark)),
                            ]
                        )
                    }
                    
                }
                
                Spacer(minLength: 32)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
            
        }
        .background(RP.bg(dark).ignoresSafeArea())
        .animation(.easeInOut(duration: 0.35), value: viewModel.isPlanValid)
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(RP.muted(dark))
            .tracking(0.6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 4)
    }

    private func planCompareCard(
        title: String, sub: String, emoji: String, accent: Color,
        rows: [(String, String, Color)]
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(accent.opacity(0.15))
                        .frame(width: 36, height: 36)
                    Text(emoji).font(.system(size: 17))
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(RP.text(dark))
                    Text(sub)
                        .font(.system(size: 11))
                        .foregroundColor(RP.muted(dark))
                }
            }
            Rectangle()
                .fill(RP.border(dark))
                .frame(height: 1)
            ForEach(rows, id: \.0) { row in
                HStack {
                    Text(row.0)
                        .font(.system(size: 12))
                        .foregroundColor(RP.muted(dark))
                    Spacer()
                    Text(row.1)
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundColor(row.2)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RP.surface(dark))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(accent.opacity(0.25), lineWidth: 1.5)
        )
        .shadow(color: accent.opacity(dark ? 0.15 : 0.08), radius: 12, x: 0, y: 4)
    }

    private var wasteIndicatorCard: some View {
        RPCard(dark: dark) {
            VStack(spacing: 12) {
                HStack {
                    Text("Waste Level")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(RP.text(dark))
                    Spacer()
                    Text(String(format: "%.1f%%", viewModel.plan.wastePercentage))
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(RP.wasteColor(dark, pct: viewModel.plan.wastePercentage))
                }
                RPProgressBar(
                    value: viewModel.plan.wastePercentage,
                    colors: RP.wasteGradient(pct: viewModel.plan.wastePercentage),
                    dark: dark
                )
                Text(viewModel.plan.wastePercentage > 25
                     ? "⚠️  High waste — optimization recommended."
                     : viewModel.plan.wastePercentage > 10
                     ? "🟡  Moderate waste — consider reducing plates."
                     : "✅  Waste within acceptable range.")
                .font(.system(size: 12))
                .foregroundColor(RP.muted(dark))
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
