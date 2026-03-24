import SwiftUI

/// Minimal black-screen loader with a slow, uneasy eye and orbiting dots (shown ~3s before first-time onboarding).
struct MysteriousLoaderView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            TimelineView(.animation(minimumInterval: 1 / 30, paused: false)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                ZStack {
                    ForEach(0..<10, id: \.self) { i in
                        let phase = t * 1.15 + Double(i) * 0.65
                        Circle()
                            .fill(Color.white.opacity(0.08 + 0.1 * (0.5 + 0.5 * sin(phase))))
                            .frame(width: 4, height: 4)
                            .offset(y: -52)
                            .rotationEffect(.degrees(Double(i) * 36 + t * 28))
                    }
                    Image(systemName: "eye.fill")
                        .font(.system(size: 48, weight: .light))
                        .foregroundStyle(
                            Color.white.opacity(0.55 + 0.35 * (0.5 + 0.5 * sin(t * 2.2)))
                        )
                        .scaleEffect(0.92 + 0.08 * (0.5 + 0.5 * sin(t * 1.8)))
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading")
            }
        }
    }
}

#Preview {
    MysteriousLoaderView()
}
