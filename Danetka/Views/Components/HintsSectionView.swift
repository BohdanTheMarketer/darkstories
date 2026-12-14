import SwiftUI

/// Progressive reveal: the host opens hints one at a time. Each hint costs the group a star,
/// so the count lives in GameManager with the rest of the running game.
struct HintsSectionView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(GameManager.self) private var gameManager
    let puzzle: Puzzle

    private var revealedCount: Int {
        min(gameManager.hintsUsed(for: puzzle), puzzle.hints.count)
    }

    private var inset: CGFloat {
        AppLayout.cardPadding(sizeClass: horizontalSizeClass)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            hintRows
        }
        .padding(inset)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    private var header: some View {
        HStack(spacing: 8) {
            GameIcon(name: "IconHint", size: 22)
            Text("Hints")
                .font(.caption.weight(.semibold))
                .foregroundStyle(GameColors.gold.opacity(0.95))
            Spacer(minLength: 0)
            Text("Each hint costs 1 star")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Color.white.opacity(0.5))
        }
    }

    private var hintRows: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(puzzle.hints.enumerated()), id: \.offset) { index, hint in
                HintRowView(
                    index: index,
                    hint: hint,
                    revealedCount: revealedCount,
                    totalHints: puzzle.hints.count,
                    onReveal: {
                        withAnimation(AppMotion.spring) {
                            gameManager.useHint(for: puzzle)
                        }
                        Haptics.lightImpact()
                    }
                )
                if index < puzzle.hints.count - 1 {
                    Divider()
                        .background(Color.white.opacity(0.12))
                }
            }
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color.black.opacity(0.45))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
            )
    }
}

private struct HintRowView: View {
    let index: Int
    let hint: String
    let revealedCount: Int
    let totalHints: Int
    let onReveal: () -> Void

    var body: some View {
        Group {
            if index < revealedCount {
                revealedBlock
            } else if index == revealedCount, revealedCount < totalHints {
                revealButton
            } else {
                lockedRow
            }
        }
    }

    private var revealedBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Hint \(index + 1)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.white.opacity(0.45))
            Text(hint)
                .font(.body)
                .foregroundStyle(Color.white.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var revealButton: some View {
        Button(action: onReveal) {
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                Text("Open hint \(index + 1)  ·  −1 ★")
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.85)
                    .lineLimit(2)
            }
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 8)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(GameColors.gold.opacity(0.16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(GameColors.gold.opacity(0.45), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open hint \(index + 1), costs one star")
    }

    private var lockedRow: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.fill")
                .foregroundStyle(Color.white.opacity(0.35))
            Text("Hint \(index + 1) — locked")
                .font(.subheadline)
                .foregroundStyle(Color.white.opacity(0.4))
        }
    }
}

#Preview {
    HintsSectionView(puzzle: MockData.puzzles[0])
        .padding()
        .background(Color.black)
        .environment(GameManager())
}
