import SwiftUI

/// Primary CTA with a subtle moving highlight while the solution stays locked.
struct ShimmerRevealButton: View {
    let title: String
    var shimmering: Bool = true
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.25))
                if shimmering {
                    TimelineView(.animation(minimumInterval: 1.0 / 45.0, paused: false)) { context in
                        let t = context.date.timeIntervalSinceReferenceDate
                        let p = CGFloat(t.truncatingRemainder(dividingBy: 2.4) / 2.4)
                        Text(title)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.35),
                                        Color.red,
                                        Color.white.opacity(0.95),
                                        Color.white.opacity(0.35),
                                    ],
                                    startPoint: UnitPoint(x: p - 0.35, y: 0.5),
                                    endPoint: UnitPoint(x: p + 0.55, y: 0.5)
                                )
                            )
                            .mask(
                                Text(title)
                                    .font(.headline.weight(.semibold))
                            )
                    }
                } else {
                    Text(title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.white)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.red.opacity(0.35))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.red.opacity(0.55), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
    }
}

#Preview {
    ShimmerRevealButton(title: "Reveal solution") {}
        .padding()
        .background(Color.black)
}
