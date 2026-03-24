import SwiftUI

struct GameSessionView: View {
    @Environment(GameManager.self) private var gameManager
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let puzzle: Puzzle

    private var hPad: CGFloat {
        let base = AppLayout.horizontalPadding(sizeClass: horizontalSizeClass)
        return horizontalSizeClass == .compact ? max(base, 20) : max(base, 24)
    }

    private var vSpace: CGFloat {
        AppLayout.sectionSpacing(sizeClass: horizontalSizeClass)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: vSpace) {
                StoryHeroImageView(puzzle: puzzle, height: 200)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))

                SessionTimerBar(elapsed: gameManager.sessionElapsed)
                    .padding(.bottom, 2)
                    .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)

                PuzzleCardView(
                    title: puzzle.title,
                    category: puzzle.category,
                    bodyText: puzzle.riddle,
                    showTitle: true
                )

                HintsSectionView(puzzle: puzzle)

                FactTrackerView(puzzle: puzzle)

                SolutionBoxView(solution: puzzle.solution)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, hPad)
            .padding(.top, 12)
            .padding(.bottom, 36)
        }
        .scrollIndicators(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Host")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    gameManager.markSolved(puzzle)
                    Haptics.success()
                } label: {
                    Image(systemName: "checkmark.circle")
                }
                .accessibilityLabel("Mark puzzle as completed")
            }
        }
        .toolbarBackground(Color.black.opacity(0.92), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            gameManager.markViewed(puzzle)
            gameManager.beginSession(with: puzzle)
        }
        .onDisappear {
            gameManager.endSession()
        }
    }
}

private struct SessionTimerBar: View {
    let elapsed: TimeInterval

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "timer")
                .foregroundStyle(Color.white.opacity(0.45))
                .symbolEffect(.pulse, options: .repeating)
            Text(format(elapsed))
                .font(.system(.body, design: .monospaced).weight(.medium))
                .foregroundStyle(Color.white.opacity(0.65))
                .minimumScaleFactor(0.85)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Session duration")
        .accessibilityValue(Text(format(elapsed)))
    }

    private func format(_ interval: TimeInterval) -> String {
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
    NavigationStack {
        GameSessionView(puzzle: MockData.puzzles[0])
            .environment(GameManager())
    }
}
