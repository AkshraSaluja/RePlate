import SwiftUI
struct SurplusView: View {
    @ObservedObject var viewModel: EventViewModel
    @State private var assessmentKey = UUID()
    private var dark: Bool { viewModel.isDark }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {

                RPPageHeader(
                    icon: "🍱",
                    title: "Surplus Manager",
                    subtitle: "Classify leftover food with offline safety rules",
                    dark: dark
                )

                
                RPCard(dark: dark) {
                    VStack(alignment: .leading, spacing: 20) {

                       
                        VStack(alignment: .leading, spacing: 10) {
                            RPFieldLabel(icon: "fork.knife.circle.fill", text: "Food Category", color: RP.amber(dark))
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(FoodCategory.allCases) { cat in
                                        CategoryChip(
                                            label: cat.rawValue,
                                            isSelected: viewModel.surplusInput.foodType == cat,
                                            dark: dark
                                        ) {
                                            viewModel.surplusInput.foodType = cat
                                        }
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            RPFieldLabel(icon: "thermometer.snowflake", text: "Storage Method", color: RP.teal(dark))
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(StorageType.allCases) { st in
                                        CategoryChip(
                                            label: st.rawValue,
                                            isSelected: viewModel.surplusInput.storageType == st,
                                            dark: dark,
                                            accentColor: RP.teal(dark)
                                        ) {
                                            viewModel.surplusInput.storageType = st
                                        }
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            RPFieldLabel(
                                icon: "clock.fill",
                                text: "Hours Since Cooked — \(String(format: "%.0f", viewModel.surplusInput.hoursSinceCooked))h",
                                color: RP.coral(dark)
                            )
                            Slider(value: $viewModel.surplusInput.hoursSinceCooked, in: 0...72, step: 0.5)
                                .tint(RP.coral(dark))
                            HStack {
                                Text("Fresh")
                                Spacer()
                                Text("72 hours")
                            }
                            .font(.system(size: 11))
                            .foregroundColor(RP.muted(dark))
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            RPFieldLabel(
                                icon: "square.stack.3d.up.fill",
                                text: "Surplus Plates — \(viewModel.surplusInput.surplusPlates)",
                                color: RP.green(dark)
                            )
                            HStack(spacing: 12) {
                                stepperButton(icon: "minus") {
                                    viewModel.surplusInput.surplusPlates = max(0, viewModel.surplusInput.surplusPlates - 1)
                                }
                                Text("\(viewModel.surplusInput.surplusPlates)")
                                    .font(.system(size: 22, weight: .heavy, design: .monospaced))
                                    .foregroundColor(RP.text(dark))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(dark ? Color.white.opacity(0.04) : Color.black.opacity(0.04))
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .stroke(RP.border(dark), lineWidth: 1.5)
                                    )
                                stepperButton(icon: "plus") {
                                    viewModel.surplusInput.surplusPlates += 1
                                }
                            }
                        }

                        RPPrimaryButton(
                            title: "Assess Food Safety",
                            icon: "checkmark.shield.fill",
                            disabled: false
                        ) {
                            assessmentKey = UUID()
                            viewModel.assessSurplus()
                        }
                    }
                }

              
                if viewModel.hasAssessed, let a = viewModel.surplusAssessment {
                    assessmentCard(a)
                        .id(assessmentKey)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.92)),
                            removal: .opacity
                        ))
                }

                Spacer(minLength: 32)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)

        }
        .background(RP.bg(dark).ignoresSafeArea())
        .animation(.spring(response: 0.45, dampingFraction: 0.72), value: viewModel.hasAssessed)
    }
    private func assessmentCard(_ a: SurplusAssessment) -> some View {
        let accent = Color(hex: a.accentHex)
        return VStack(spacing: 18) {
            Text(a.emoji)
                .font(.system(size: 56))
            Text(a.fate.rawValue)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundColor(accent)
            Text(a.recommendation)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(RP.muted(dark))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
            Button {
                
            } label: {
                Text(a.actionLabel)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(accent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(accent.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(accent.opacity(0.4), lineWidth: 1.5)
                    )
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(RP.surface(dark))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(accent.opacity(0.3), lineWidth: 2)
        )
        .shadow(color: accent.opacity(dark ? 0.2 : 0.1), radius: 20, x: 0, y: 8)
    }

    private func stepperButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(RP.text(dark))
                .frame(width: 44, height: 44)
                .background(dark ? Color.white.opacity(0.05) : Color.black.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(RP.border(dark), lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
    }
}

struct CategoryChip: View {
    var label: String
    var isSelected: Bool
    var dark: Bool
    var accentColor: Color? = nil
    var action: () -> Void

    private var accent: Color { accentColor ?? (dark ? Color(hex: "#f59e0b") : Color(hex: "#d97706")) }

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 13, weight: isSelected ? .bold : .medium))
                .foregroundColor(isSelected ? accent : (dark ? Color(hex: "#9ca3af") : Color(hex: "#6b7280")))
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(isSelected ? accent.opacity(0.15) : Color.clear)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? accent.opacity(0.6) : (dark ? Color.white.opacity(0.1) : Color.black.opacity(0.1)), lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}
