import SwiftUI

struct SolutionBoxView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let solution: String
    var onRevealed: (() -> Void)?

    @State private var isRevealed = false
    @State private var showConfirm = false

    private var inset: CGFloat {
        AppLayout.cardPadding(sizeClass: horizontalSizeClass)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                GameIcon(name: isRevealed ? "IconReveal" : "IconLocked", size: 22)
                Text("Solution")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(GameColors.gold.opacity(0.95))
                Spacer(minLength: 0)
                if !isRevealed {
                    Text("Host only")
                        .font(.caption2.weight(.bold))
                        .textCase(.uppercase)
                        .foregroundStyle(Color.white.opacity(0.5))
                }
            }

            if isRevealed {
                Text(solution)
                    .font(.body)
                    .foregroundStyle(Color.white.opacity(0.95))
                    .multilineTextAlignment(.leading)
                    .lineSpacing(5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                lockedCard
            }
        }
        .padding(inset)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.45))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(GameColors.gold.opacity(isRevealed ? 0.45 : 0.2), lineWidth: 1)
                )
        )
        .animation(.easeInOut(duration: 0.25), value: isRevealed)
    }

    /// Blurred answer with one clear button. Tapping it asks once, so a stray tap never spoils the story.
    private var lockedCard: some View {
        VStack(spacing: 12) {
            Text("Open it only when the group gives up or has cracked it.")
                .font(.footnote)
                .foregroundStyle(Color.white.opacity(0.65))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                Haptics.lightImpact()
                showConfirm = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "eye.fill")
                    Text("Show the answer")
                }
                .font(.headline.weight(.bold))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(GameColors.gold))
            }
            .danetkaPressScale()
            .accessibilityHint("Only the host should look.")
        }
        .confirmationDialog("Show the answer?", isPresented: $showConfirm, titleVisibility: .visible) {
            Button("Show the answer") { reveal() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Only the host should look at the screen.")
        }
    }

    private func reveal() {
        guard !isRevealed else { return }
        Haptics.success()
        withAnimation(AppMotion.spring) {
            isRevealed = true
        }
        onRevealed?()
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
