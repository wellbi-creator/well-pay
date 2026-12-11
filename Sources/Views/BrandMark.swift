import SwiftUI

struct WellPayBrandMark: View {
    var size: CGFloat = 56

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.29, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.20, green: 0.13, blue: 0.43),
                            Color(red: 0.055, green: 0.045, blue: 0.16)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            RoundedRectangle(cornerRadius: size * 0.29, style: .continuous)
                .stroke(.white.opacity(0.20), lineWidth: 0.8)

            WaverMark()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(red: 0.91, green: 0.85, blue: 1.0),
                            Color(red: 0.68, green: 0.49, blue: 1.0),
                            Color(red: 0.43, green: 0.25, blue: 0.98)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: size * 0.105, lineCap: .round, lineJoin: .round)
                )
                .padding(size * 0.19)
                .shadow(color: WellPayTheme.accent.opacity(0.65), radius: size * 0.12)
        }
        .frame(width: size, height: size)
        .shadow(color: WellPayTheme.accent.opacity(0.20), radius: size * 0.22, y: size * 0.08)
        .accessibilityLabel("Well Pay")
    }
}

private struct WaverMark: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.24))
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY - rect.height * 0.18),
            control1: CGPoint(x: rect.width * 0.22, y: rect.minY + rect.height * 0.24),
            control2: CGPoint(x: rect.width * 0.30, y: rect.maxY)
        )
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.24),
            control1: CGPoint(x: rect.width * 0.70, y: rect.maxY),
            control2: CGPoint(x: rect.width * 0.78, y: rect.minY + rect.height * 0.24)
        )
        return path
    }
}

struct WellPayBrandLockup: View {
    var markSize: CGFloat = 62
    var alignment: HorizontalAlignment = .center

    var body: some View {
        VStack(spacing: 15) {
            WellPayBrandMark(size: markSize)
            VStack(spacing: 5) {
                Text("WELL PAY")
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                    .tracking(4.5)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, WellPayTheme.accentLight],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                Text("ТВОИ ФИНАНСЫ. ТВОИ ПРАВИЛА.")
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .tracking(1.7)
                    .foregroundStyle(WellPayTheme.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}
