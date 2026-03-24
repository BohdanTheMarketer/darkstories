import SwiftUI

struct SolutionBoxView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let solution: String
    var onRevealed: (() -> Void)?

    @State private var isRevealed = false
    @State private var isAuthenticating = false

    private var inset: CGFloat {
        AppLayout.cardPadding(sizeClass: horizontalSizeClass)
    }

    private var lockedPadding: CGFloat {
        horizontalSizeClass == .compact ? 14 : 20
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: isRevealed ? "lightbulb.fill" : "lock.fill")
                    .foregroundStyle(Color.red)
                Text("Solution")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.red.opacity(0.9))
                Spacer(minLength: 0)
            }

            ZStack(alignment: .topLeading) {
                if isRevealed {
                    Text(solution)
                        .font(.body)
                        .foregroundStyle(Color.white.opacity(0.95))
                        .multilineTextAlignment(.leading)
                        .lineSpacing(5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel("Solution text")
                } else {
                    ZStack {
                        Text(solution)
                            .font(.body)
                            .blur(radius: 14)
                            .foregroundStyle(Color.white.opacity(0.2))
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityHidden(true)

                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(.thickMaterial)
                            .environment(\.colorScheme, .dark)

                        VStack(spacing: 12) {
                            Image(systemName: "lock.fill")
                                .font(.title2)
                                .foregroundStyle(Color.red.opacity(0.9))
                            ShimmerRevealButton(title: "Hold to reveal", shimmering: true) {}
                                .allowsHitTesting(false)
                                .frame(maxWidth: .infinity)
                            Text("Long press, then confirm with Face ID or passcode.")
                                .font(.footnote)
                                .foregroundStyle(Color.white.opacity(0.55))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(lockedPadding)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
                    )
                    .contentShape(Rectangle())
                    .onLongPressGesture(minimumDuration: 0.8, pressing: nil) {
                        Task { await attemptReveal() }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Solution locked. Long press to reveal. Requires authentication.")
                    .accessibilityHint("Hold to unlock with Face ID or passcode.")
                }
            }
            .animation(.easeInOut(duration: 0.25), value: isRevealed)

            if isAuthenticating {
                ProgressView()
                    .tint(Color.red)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(inset)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }

    @MainActor
    private func attemptReveal() async {
        guard !isRevealed, !isAuthenticating else { return }
        Haptics.success()
        isAuthenticating = true
        let ok = await BiometricGate.authenticate(reason: "Reveal the solution without spoilers.")
        isAuthenticating = false
        if ok {
            isRevealed = true
            Haptics.success()
            onRevealed?()
        } else {
            Haptics.error()
        }
    }
}

#Preview {
    SolutionBoxView(solution: "He is short and can only reach the seventh floor button.")
        .padding()
        .background(Color.black)
}
