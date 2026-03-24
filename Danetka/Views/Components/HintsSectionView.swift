import SwiftUI

/// Progressive reveal: host taps to disclose hints one at a time (session-local UI state).
struct HintsSectionView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let puzzle: Puzzle
    @State private var revealedCount = 0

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
        .onChange(of: puzzle.id) { _, _ in
            revealedCount = 0
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .foregroundStyle(Color.red)
            Text("Host hints")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.red.opacity(0.9))
            Spacer(minLength: 0)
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
                        revealedCount += 1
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
            .fill(Color.white.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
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
                Image(systemName: "hand.tap.fill")
                Text("Reveal hint \(index + 1)")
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
                    .fill(Color.red.opacity(0.28))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Color.red.opacity(0.45), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Reveal hint \(index + 1)")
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
}
