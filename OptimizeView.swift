import SwiftUI
struct OptimizeView: View {
    @ObservedObject var viewModel: EventViewModel
    @State private var appeared = false
    private var dark: Bool { viewModel.isDark }
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {

                RPPageHeader(
                    icon: "✨",
                    title: "Optimize",
                    subtitle: "Smart planning, less waste, more savings",
                    dark: dark
                )

                if viewModel.isPlanValid {
                    optimizeContent
                        .onAppear {
                            appeared = false
                            withAnimation(.spring(response: 0.55, dampingFraction: 0.78).delay(0.05)) {
                                appeared = true
                            }
                        }
                        .onDisappear { appeared = false }
                } else {
                    RPEmptyState(
                        icon: "✨",
                        title: "No plan yet",
                        subtitle: "Head to the Plan tab and enter your event details to unlock optimization.",
                        dark: dark
                    )
                }

                Spacer(minLength: 32)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)

        }
        .background(RP.bg(dark).ignoresSafeArea())
    }
    @ViewBuilder
    private var optimizeContent: some View {
        // Summary banner
        RPCard(dark: dark, accentColor: RP.amber(dark)) {
            VStack(spacing: 14) {
                Text("Savings Summary".uppercased())
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(RP.muted(dark))
                    .tracking(0.6)
                    .frame(maxWidth: .infinity, alignment: .leading)

                RPMetricTriple(
                    items: [
                        ("\(viewModel.plan.platesReduced) plates", "Plates Reduced", RP.amber(dark)),
                        ("$\(String(format: "%.2f", viewModel.plan.optimizedSavings))", "Money Saved", RP.green(dark)),
                        (String(format: "%.0f%%", viewModel.plan.wasteReductionPercentage), "Waste Reduced", RP.teal(dark)),
                    ],
                    dark: dark
                )
            }
        }
        .scaleEffect(appeared ? 1 : 0.92)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.5, dampingFraction: 0.75), value: appeared)

        ForEach(compareRows.indices, id: \.self) { i in
            let row = compareRows[i]
            compareCard(row: row)
                .offset(y: appeared ? 0 : 20)
                .opacity(appeared ? 1 : 0)
                .animation(
                    .spring(response: 0.5, dampingFraction: 0.75)
                    .delay(Double(i) * 0.08 + 0.1),
                    value: appeared
                )
        }

        RPCard(dark: dark) {
            VStack(alignment: .leading, spacing: 16) {
                Text("📉  Waste Reduction")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(RP.text(dark))

                VStack(alignment: .leading, spacing: 6) {
                    barRow(
                        label: "Before",
                        value: String(format: "%.1f%%", viewModel.plan.wastePercentage),
                        valueColor: RP.coral(dark),
                        pct: viewModel.plan.wastePercentage,
                        colors: [Color(hex: "#f59e0b"), Color(hex: "#fb7185")]
                    )
                    barRow(
                        label: "After Optimization",
                        value: String(format: "%.1f%%", optimizedWastePct),
                        valueColor: RP.green(dark),
                        pct: optimizedWastePct,
                        colors: [Color(hex: "#4ade80"), Color(hex: "#2dd4bf")]
                    )
                }
            }
        }
        .offset(y: appeared ? 0 : 20)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.34), value: appeared)
    }
    private var optimizedWastePct: Double {
        guard viewModel.plan.optimizedPlates > 0 else { return 0 }
        return Double(viewModel.plan.optimizedSurplus) / Double(viewModel.plan.optimizedPlates) * 100
    }

    private struct CompareRow {
        var title: String
        var icon: String
        var curVal: String
        var optVal: String
        var curColor: Color
        var optColor: Color
    }

    private var compareRows: [CompareRow] {[
        CompareRow(title: "Plates Prepared", icon: "fork.knife",
                   curVal: "\(viewModel.plan.platesPrepared)", optVal: "\(viewModel.plan.optimizedPlates)",
                   curColor: RP.coral(dark), optColor: RP.green(dark)),
        CompareRow(title: "Surplus Plates",  icon: "tray.full.fill",
                   curVal: "\(viewModel.plan.surplusPlates)", optVal: "\(viewModel.plan.optimizedSurplus)",
                   curColor: RP.coral(dark), optColor: RP.teal(dark)),
        CompareRow(title: "Waste Cost",      icon: "dollarsign.circle",
                   curVal: "$\(String(format: "%.2f", viewModel.plan.wasteCost))",
                   optVal: "$\(String(format: "%.2f", viewModel.plan.optimizedWaste))",
                   curColor: RP.coral(dark), optColor: RP.green(dark)),
    ]}

    private func compareCard(row: CompareRow) -> some View {
        RPCard(dark: dark) {
            VStack(alignment: .leading, spacing: 14) {
                Label(row.title, systemImage: row.icon)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(RP.text(dark))

                HStack(spacing: 10) {
                    metricBox(value: row.curVal, label: "Current", color: row.curColor)
                    Image(systemName: "arrow.right")
                        .foregroundColor(RP.muted(dark))
                        .font(.system(size: 14, weight: .semibold))
                    metricBox(value: row.optVal, label: "Optimized", color: row.optColor)
                }
            }
        }
    }

    private func metricBox(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .heavy, design: .monospaced))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(RP.muted(dark))
                .textCase(.uppercase)
                .tracking(0.3)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(color.opacity(0.25), lineWidth: 1)
        )
    }

    private func barRow(label: String, value: String, valueColor: Color, pct: Double, colors: [Color]) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(label)
                    .font(.system(size: 12))
                    .foregroundColor(RP.muted(dark))
                Spacer()
                Text(value)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(valueColor)
            }
            RPProgressBar(value: pct, colors: colors, dark: dark)
        }
    }
}
