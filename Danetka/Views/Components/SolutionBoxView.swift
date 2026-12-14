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

/// Shown after the solution is revealed: lets the host record whether the group solved the story.
/// Before this, revealing an answer never counted towards progress.
struct SolvedCheckInView: View {
    @Environment(GameManager.self) private var gameManager
    let puzzle: Puzzle

    @State private var dismissedAsUnsolved = false

    var body: some View {
        Group {
            if gameManager.isSolved(puzzle) {
                solvedBanner
            } else if !dismissedAsUnsolved {
                question
            }
        }
        .animation(AppMotion.spring, value: gameManager.isSolved(puzzle))
        .animation(AppMotion.spring, value: dismissedAsUnsolved)
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Did your group crack it?")
                .font(.headline)
                .foregroundStyle(Color.white)
            HStack(spacing: 10) {
                Button {
                    gameManager.markSolved(puzzle)
                    Haptics.success()
                } label: {
                    Label("We cracked it", systemImage: "checkmark")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.green.opacity(0.85))

                Button {
                    dismissedAsUnsolved = true
                    Haptics.lightImpact()
                } label: {
                    Text("Not this time")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
                .tint(Color.white)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.06))
        )
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }

    private var solvedBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.title2)
                .foregroundStyle(Color.green)
                .symbolEffect(.bounce, value: gameManager.isSolved(puzzle))
            VStack(alignment: .leading, spacing: 2) {
                Text("Solved")
                    .font(.headline)
                    .foregroundStyle(Color.white)
                if let best = gameManager.bestSolveTime(puzzle) {
                    Text("Best time \(SolveTimeFormat.string(best))")
                        .font(.subheadline)
                        .foregroundStyle(Color.white.opacity(0.6))
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.green.opacity(0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.green.opacity(0.35), lineWidth: 1)
                )
        )
        .accessibilityElement(children: .combine)
        .transition(.scale(scale: 0.95).combined(with: .opacity))
    }
}

enum SolveTimeFormat {
    static func string(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval))
        let s = total % 60
        let m = (total / 60) % 60
        let h = total / 3600
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}

#Preview {
    SolutionBoxView(solution: "He is short and can only reach the seventh floor button.")
        .padding()
        .background(Color.black)
}
