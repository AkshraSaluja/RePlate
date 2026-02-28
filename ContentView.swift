import SwiftUI
struct ImpactView: View {
    @ObservedObject var viewModel: EventViewModel
    @State private var appeared = false
    private var dark: Bool { viewModel.isDark }
    private var metrics: ImpactMetrics { viewModel.impactMetrics }
    var body: some View {
        ZStack {
            RP.bg(dark).ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    RPPageHeader(icon: "🌿", title: "Impact",
                                 subtitle: "The real environmental cost of food waste", dark: dark)

                    if viewModel.isPlanValid {
                        impactContent
                    } else {
                        RPEmptyState(icon: "🌿", title: "No data yet",
                                     subtitle: "Add a plan to see the environmental impact of your food waste.", dark: dark)
                    }
                    Spacer(minLength: 32)
                }
                .padding(.horizontal, 18)
    
            }
        }
        .onAppear  { withAnimation(.spring(response: 0.55, dampingFraction: 0.75).delay(0.1)) { appeared = true  } }
        .onDisappear { appeared = false }
    }

    @ViewBuilder
    private var impactContent: some View {
        let items: [(String, Color, String, String, String)] = [
            ("☁️", Color(hex: "#6b7280"), "CO₂ Impact",
             String(format: "%.2f kg", metrics.co2Kilograms),
             "Carbon from \(viewModel.plan.surplusPlates) surplus plates"),
            ("💧", RP.teal(dark), "Water Wasted",
             String(format: "%.0f L", metrics.waterLiters),
             "Agricultural water footprint"),
            ("🍽️", RP.amber(dark), "Meals Lost",
             "\(metrics.mealsServed) meals",
             "Could have fed this many people"),
        ]
        ForEach(Array(items.enumerated()), id: \.offset) { i, item in
            impactRow(icon: item.0, color: item.1, title: item.2, value: item.3, sub: item.4)
                .offset(x: appeared ? 0 : -20)
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.75).delay(Double(i) * 0.08), value: appeared)
        }

        let saved = ImpactCalculator.calculate(surplusPlates: viewModel.plan.platesReduced)
        RPCard(dark: dark, accentColor: RP.green(dark)) {
            VStack(spacing: 14) {
                Text("🌱  Optimised Savings".uppercased())
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(RP.muted(dark))
                    .tracking(0.6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: 10) {
                    savedBox(value: String(format: "%.2f kg", saved.co2Kilograms), label: "CO₂ Saved",   color: RP.green(dark))
                    savedBox(value: String(format: "%.0f L",  saved.waterLiters),  label: "Water Saved", color: RP.teal(dark))
                    savedBox(value: "\(saved.mealsServed)",                        label: "Meals Saved", color: RP.amber(dark))
                }
            }
        }
        .offset(y: appeared ? 0 : 18).opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.28), value: appeared)

        RPCard(dark: dark) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(RP.muted(dark)).font(.system(size: 14)).padding(.top, 1)
                Text("Each plate ≈ 0.5 kg food → **1.25 kg CO₂** and **200 L** water. All calculations are offline and rule-based.")
                    .font(.system(size: 13)).foregroundColor(RP.muted(dark)).lineSpacing(3)
            }
        }
        .offset(y: appeared ? 0 : 18).opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.36), value: appeared)
    }

    private func impactRow(icon: String, color: Color, title: String, value: String, sub: String) -> some View {
        RPCard(dark: dark) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(color.opacity(0.18))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(color.opacity(0.3), lineWidth: 1))
                        .frame(width: 52, height: 52)
                    Text(icon).font(.system(size: 24))
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: 11, weight: .bold))
                        .foregroundColor(RP.muted(dark)).textCase(.uppercase).tracking(0.5)
                    Text(value).font(.system(size: 24, weight: .heavy, design: .monospaced))
                        .foregroundColor(RP.text(dark))
                    Text(sub).font(.system(size: 12)).foregroundColor(RP.muted(dark))
                }
                Spacer()
            }
        }
    }

    private func savedBox(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 14, weight: .heavy, design: .monospaced)).foregroundColor(color)
            Text(label).font(.system(size: 10, weight: .semibold)).foregroundColor(RP.muted(dark))
                .textCase(.uppercase).tracking(0.3).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
        .background(color.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(color.opacity(0.25), lineWidth: 1))
    }
}
struct ContentView: View {
    @StateObject private var viewModel = EventViewModel()
    private var dark: Bool { viewModel.isDark }
    private let tabItems: [(tag: Int, label: String, sfIcon: String)] = [
        (0, "Plan",     "calendar"),
        (1, "Optimize", "sparkles"),
        (2, "Surplus",  "tray.full.fill"),
        (3, "Impact",   "leaf.fill"),
    ]
    var body: some View {
        ZStack {
            RP.bg(dark).ignoresSafeArea()
            ambientOrbs
            VStack(spacing: 0) {
                topBar

                TabView(selection: Binding(
                    get: { viewModel.selectedTab },
                    set: { viewModel.selectedTab = $0 }
                )) {
                    PlanView(viewModel: viewModel)     .tag(0)
                    OptimizeView(viewModel: viewModel) .tag(1)
                    SurplusView(viewModel: viewModel)  .tag(2)
                    ImpactView(viewModel: viewModel)   .tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                customTabBar
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .preferredColorScheme(dark ? .dark : .light)
        .animation(.easeInOut(duration: 0.3), value: dark)
    }
    private var ambientOrbs: some View {
        GeometryReader { geo in
            ZStack {
                Circle()
                    .fill(RP.amber(dark).opacity(dark ? 0.07 : 0.05))
                    .frame(width: 380, height: 380)
                    .blur(radius: 80)
                    .offset(x: geo.size.width * 0.45, y: -80)
                Circle()
                    .fill(RP.coral(dark).opacity(dark ? 0.05 : 0.03))
                    .frame(width: 280, height: 280)
                    .blur(radius: 70)
                    .offset(x: -50, y: geo.size.height * 0.58)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
    private var topBar: some View {
        HStack(alignment: .center) {
            
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 8) {
                    Image(systemName: "fork.knife.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(RP.amber(dark))
                    Text("RePlate")
                        .font(.system(size: 19, weight: .heavy, design: .rounded))
                        .foregroundColor(RP.text(dark))
                }
                Text("Smart food planning, zero waste")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(RP.muted(dark))
                    .padding(.leading, 28)
            }
            Spacer()
            HStack(spacing: 6) {
                Text(dark ? "Dark" : "Light")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(RP.muted(dark))
                RPDarkToggle(isDark: $viewModel.isDark)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .overlay(Rectangle().fill(RP.border(dark)).frame(height: 1), alignment: .bottom)
    }
    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(tabItems, id: \.tag) { item in
                let isActive = viewModel.selectedTab == item.tag
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.72)) {
                        viewModel.selectedTab = item.tag
                    }
                } label: {
                    VStack(spacing: 3) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(isActive ? RP.amberGlow(dark) : Color.clear)
                                .frame(width: 44, height: 32)
                            if item.tag == 0 {
                                // Live mini calendar badge
                                tabCalendarIcon(isActive: isActive)
                            } else {
                                Image(systemName: item.sfIcon)
                                    .font(.system(size: 16, weight: isActive ? .semibold : .regular))
                                    .foregroundColor(isActive ? RP.amber(dark) : RP.muted(dark))
                            }
                        }
                        Text(item.label)
                            .font(.system(size: 10, weight: isActive ? .bold : .regular))
                            .foregroundColor(isActive ? RP.amber(dark) : RP.muted(dark))
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .animation(.spring(response: 0.3, dampingFraction: 0.72), value: isActive)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 28)
        .padding(.horizontal, 8)
        .background(.ultraThinMaterial)
        .overlay(Rectangle().fill(RP.border(dark)).frame(height: 1), alignment: .top)
    }
    private func tabCalendarIcon(isActive: Bool) -> some View {
        VStack(spacing: 0) {
           
            Text(Date().formatted(.dateTime.month(.abbreviated)).uppercased())
                .font(.system(size: 5, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 22, height: 7)
                .background(isActive ? RP.coral(dark) : RP.muted(dark))
                .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
            
            Text(Date().formatted(.dateTime.day()))
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundColor(isActive ? RP.amber(dark) : RP.muted(dark))
                .frame(width: 22, height: 14)
        }
        .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .stroke(isActive ? RP.coral(dark).opacity(0.5) : RP.muted(dark).opacity(0.3), lineWidth: 1)
        )
    }
}
