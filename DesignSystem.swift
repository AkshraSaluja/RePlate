import SwiftUI
extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var val: UInt64 = 0
        Scanner(string: h).scanHexInt64(&val)
        let r = Double((val >> 16) & 0xFF) / 255
        let g = Double((val >>  8) & 0xFF) / 255
        let b = Double( val        & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
struct RP {
    struct Dark {
        static let bg         = Color(hex: "#0e0f11")
        static let surface    = Color(hex: "#16181c")
        static let border     = Color.white.opacity(0.07)
        static let borderHi   = Color.white.opacity(0.14)
        static let text       = Color(hex: "#f0ede8")
        static let muted      = Color(hex: "#6b7280")
        static let amber      = Color(hex: "#f59e0b")
        static let amberGlow  = Color(hex: "#f59e0b").opacity(0.15)
        static let coral      = Color(hex: "#fb7185")
        static let coralGlow  = Color(hex: "#fb7185").opacity(0.15)
        static let teal       = Color(hex: "#2dd4bf")
        static let tealGlow   = Color(hex: "#2dd4bf").opacity(0.12)
        static let green      = Color(hex: "#4ade80")
        static let greenGlow  = Color(hex: "#4ade80").opacity(0.12)
    }
    struct Light {
        static let bg         = Color(hex: "#f7f4ef")
        static let surface    = Color.white
        static let border     = Color.black.opacity(0.08)
        static let borderHi   = Color.black.opacity(0.15)
        static let text       = Color(hex: "#1a1714")
        static let muted      = Color(hex: "#9ca3af")
        static let amber      = Color(hex: "#d97706")
        static let amberGlow  = Color(hex: "#d97706").opacity(0.10)
        static let coral      = Color(hex: "#e11d48")
        static let coralGlow  = Color(hex: "#e11d48").opacity(0.08)
        static let teal       = Color(hex: "#0d9488")
        static let tealGlow   = Color(hex: "#0d9488").opacity(0.08)
        static let green      = Color(hex: "#16a34a")
        static let greenGlow  = Color(hex: "#16a34a").opacity(0.08)
    }
    static func bg(_ d: Bool)        -> Color { d ? Dark.bg        : Light.bg        }
    static func surface(_ d: Bool)   -> Color { d ? Dark.surface   : Light.surface   }
    static func border(_ d: Bool)    -> Color { d ? Dark.border    : Light.border    }
    static func borderHi(_ d: Bool)  -> Color { d ? Dark.borderHi  : Light.borderHi  }
    static func text(_ d: Bool)      -> Color { d ? Dark.text      : Light.text      }
    static func muted(_ d: Bool)     -> Color { d ? Dark.muted     : Light.muted     }
    static func amber(_ d: Bool)     -> Color { d ? Dark.amber     : Light.amber     }
    static func amberGlow(_ d: Bool) -> Color { d ? Dark.amberGlow : Light.amberGlow }
    static func coral(_ d: Bool)     -> Color { d ? Dark.coral     : Light.coral     }
    static func coralGlow(_ d: Bool) -> Color { d ? Dark.coralGlow : Light.coralGlow }
    static func teal(_ d: Bool)      -> Color { d ? Dark.teal      : Light.teal      }
    static func tealGlow(_ d: Bool)  -> Color { d ? Dark.tealGlow  : Light.tealGlow  }
    static func green(_ d: Bool)     -> Color { d ? Dark.green     : Light.green     }
    static func greenGlow(_ d: Bool) -> Color { d ? Dark.greenGlow : Light.greenGlow }

    static func wasteColor(_ d: Bool, pct: Double) -> Color {
        pct < 10 ? RP.green(d) : pct < 25 ? RP.amber(d) : RP.coral(d)
    }
    static func wasteGradient(pct: Double) -> [Color] {
        if pct < 10  { return [Color(hex: "#4ade80"), Color(hex: "#2dd4bf")] }
        if pct < 25  { return [Color(hex: "#f59e0b"), Color(hex: "#f97316")] }
        return [Color(hex: "#f59e0b"), Color(hex: "#fb7185")]
    }
    static let gradientGreen  = [Color(hex: "#4ade80"), Color(hex: "#2dd4bf")]
    static let gradientAmber  = [Color(hex: "#f59e0b"), Color(hex: "#f97316")]
    static let gradientCoral  = [Color(hex: "#f59e0b"), Color(hex: "#fb7185")]
}
struct RPCard<Content: View>: View {
    var dark: Bool
    var accentColor: Color? = nil
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(20)
            .background(RP.surface(dark))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(
                        accentColor?.opacity(0.25) ?? RP.border(dark),
                        lineWidth: 1.5
                    )
            )
            .shadow(
                color: (accentColor ?? Color.black).opacity(dark ? 0.22 : 0.07),
                radius: 16, x: 0, y: 6
            )
    }
}
struct RPFieldLabel: View {
    var icon: String
    var text: String
    var color: Color

    var body: some View {
        Label(text, systemImage: icon)
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundColor(color)
            .textCase(.uppercase)
            .tracking(0.6)
    }
}
struct RPTextInput: View {
    var placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .numberPad
    var dark: Bool

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(keyboardType)
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(RP.text(dark))
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .background(dark ? Color.white.opacity(0.04) : Color.black.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(RP.border(dark), lineWidth: 1.5)
            )
    }
}
struct RPPrimaryButton: View {
    var title: String
    var icon: String
    var disabled: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .foregroundColor(disabled ? Color.white.opacity(0.35) : Color(hex: "#0e0f11"))
            .background {
                if disabled {
                    Color.gray.opacity(0.28)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                } else {
                    LinearGradient(
                        colors: [Color(hex: "#f59e0b"), Color(hex: "#f97316")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: Color(hex: "#f59e0b").opacity(0.35), radius: 12, x: 0, y: 4)
                }
            }
        }
        .disabled(disabled)
        .animation(.easeInOut(duration: 0.2), value: disabled)
    }
}
struct RPMetricTriple: View {
    var items: [(label: String, value: String, color: Color)]
    var dark: Bool

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { i, item in
                VStack(spacing: 4) {
                    Text(item.value)
                        .font(.system(size: 17, weight: .heavy, design: .monospaced))
                        .foregroundColor(item.color)
                    Text(item.label)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(RP.muted(dark))
                        .textCase(.uppercase)
                        .tracking(0.3)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity)
                if i < items.count - 1 {
                    Rectangle()
                        .fill(RP.border(dark))
                        .frame(width: 1, height: 36)
                }
            }
        }
    }
}
struct RPProgressBar: View {
    var value: Double
    var colors: [Color]
    var dark: Bool
    @State private var pct: CGFloat = 0
    private var barGradient: LinearGradient {
        LinearGradient(
            colors: colors.isEmpty ? [Color.gray] : colors,
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(dark ? Color.white.opacity(0.07) : Color.black.opacity(0.07))
                    .frame(height: 8)
                Capsule()
                    .fill(barGradient)
                    .frame(width: max(geo.size.width * pct, 0), height: 8)
            }
            .frame(height: 8)
            .onAppear {
                withAnimation(.spring(response: 0.85, dampingFraction: 0.72).delay(0.18)) {
                    pct = CGFloat(min(value / 100.0, 1.0))
                }
            }
            .onChange(of: value) { newVal in
                withAnimation(.spring(response: 0.7, dampingFraction: 0.78)) {
                    pct = CGFloat(min(newVal / 100.0, 1.0))
                }
            }
        }
        .frame(height: 8)
    }
}
struct RPPageHeader: View {
    var icon: String
    var title: String
    var subtitle: String
    var dark: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(RP.amberGlow(dark))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(RP.amber(dark).opacity(0.4), lineWidth: 1)
                        )
                        .frame(width: 44, height: 44)
                    Text(icon).font(.system(size: 22))
                }
                Text(title)
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundColor(RP.text(dark))
            }
            Text(subtitle)
                .font(.system(size: 14))
                .foregroundColor(RP.muted(dark))
                .padding(.leading, 56)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 24)
        .padding(.bottom, 8)
    }
}
struct RPDarkToggle: View {
    @Binding var isDark: Bool

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                isDark.toggle()
            }
        } label: {
            ZStack(alignment: isDark ? .trailing : .leading) {
                Capsule()
                    .fill(isDark ? Color(hex: "#f59e0b").opacity(0.18) : Color.black.opacity(0.07))
                    .overlay(
                        Capsule().stroke(
                            isDark ? Color(hex: "#f59e0b").opacity(0.5) : Color.black.opacity(0.12),
                            lineWidth: 1.5
                        )
                    )
                    .frame(width: 48, height: 28)
                Circle()
                    .fill(isDark ? Color(hex: "#f59e0b") : Color(hex: "#9ca3af"))
                    .frame(width: 20, height: 20)
                    .padding(.horizontal, 4)
                    .shadow(color: isDark ? Color(hex: "#f59e0b").opacity(0.45) : .clear, radius: 6)
            }
        }
        .buttonStyle(.plain)
    }
}
struct RPEmptyState: View {
    var icon: String
    var title: String
    var subtitle: String
    var dark: Bool

    var body: some View {
        VStack(spacing: 14) {
            Text(icon).font(.system(size: 58))
            Text(title)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(RP.text(dark))
            Text(subtitle)
                .font(.system(size: 14))
                .foregroundColor(RP.muted(dark))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity)
        .padding(48)
    }
}
