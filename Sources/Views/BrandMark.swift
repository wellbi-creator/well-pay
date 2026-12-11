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

            WellPayLetterW()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(red: 0.94, green: 0.90, blue: 1.0),
                            Color(red: 0.70, green: 0.52, blue: 1.0),
                            Color(red: 0.45, green: 0.28, blue: 0.98)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(
                        lineWidth: size * 0.105,
                        lineCap: .round,
                        lineJoin: .round
                    )
                )
                .padding(size * 0.19)
                .shadow(color: WellPayTheme.accent.opacity(0.55), radius: size * 0.10)
        }
        .frame(width: size, height: size)
        .shadow(color: WellPayTheme.accent.opacity(0.20), radius: size * 0.22, y: size * 0.08)
        .accessibilityLabel("Well Pay")
    }
}

private struct WellPayLetterW: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.08, y: rect.height * 0.18))
        path.addLine(to: CGPoint(x: rect.width * 0.28, y: rect.height * 0.82))
        path.addLine(to: CGPoint(x: rect.width * 0.50, y: rect.height * 0.42))
        path.addLine(to: CGPoint(x: rect.width * 0.72, y: rect.height * 0.82))
        path.addLine(to: CGPoint(x: rect.width * 0.92, y: rect.height * 0.18))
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
