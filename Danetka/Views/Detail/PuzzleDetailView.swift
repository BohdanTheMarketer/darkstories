import SwiftUI

struct PuzzleDetailView: View {
    @Environment(GameManager.self) private var gameManager
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let puzzle: Puzzle

    @State private var phase: DetailPhase = .ready
    @State private var countdownTask: Task<Void, Never>?
    @State private var revealedSolution = false

    /// Slightly wider than default so titles and buttons stay inside safe layout on narrow devices.
    private var hPad: CGFloat {
        let base = AppLayout.horizontalPadding(sizeClass: horizontalSizeClass)
        return horizontalSizeClass == .compact ? max(base, 20) : max(base, 24)
    }

    private var vSpace: CGFloat {
        AppLayout.sectionSpacing(sizeClass: horizontalSizeClass)
    }

    private enum DetailPhase: Equatable {
        case ready
        case countingDown(Int)
        case playing
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: vSpace) {
                StoryHeroImageView(puzzle: puzzle)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.98)),
                        removal: .opacity
                    ))

                Group {
                    switch phase {
                    case .ready:
                        startGamePanel
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    case .countingDown(let n):
                        countdownPanel(n)
                            .transition(.scale.combined(with: .opacity))
                    case .playing:
                        playingStack
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
                .animation(AppMotion.spring, value: phase)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, hPad)
            .padding(.top, 12)
            .padding(.bottom, 36)
        }
        .scrollIndicators(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Puzzle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                NavigationLink {
                    GameSessionView(puzzle: puzzle)
                } label: {
                    Image(systemName: "person.wave.2.fill")
                }
                .accessibilityLabel("Open host session")

                SolvedToggleButton(puzzle: puzzle)
            }
        }
        .toolbarBackground(Color.black.opacity(0.92), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            // Coming back from the host screen, or reopening a story mid-game: keep the same timer.
            if gameManager.hasRunningSession(for: puzzle) {
                phase = .playing
                gameManager.beginSession(with: puzzle)
            }
        }
        .onDisappear {
            countdownTask?.cancel()
            countdownTask = nil
            if phase == .playing {
                gameManager.endSession()
            }
        }
    }

    private var startGamePanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(puzzle.title)
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.white)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                DifficultyBadge(difficulty: puzzle.difficulty)
                if gameManager.isSolved(puzzle) {
                    Label("Solved", systemImage: "checkmark.seal.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.green)
                }
                if let best = gameManager.bestSolveTime(puzzle) {
                    Label(SolveTimeFormat.string(best), systemImage: "stopwatch")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.white.opacity(0.6))
                        .accessibilityLabel("Best time \(SolveTimeFormat.string(best))")
                }
            }

            Text("When your group is ready, start the timer and read the riddle aloud. Players ask yes-or-no questions; you answer only yes, no, or irrelevant.")
                .font(.subheadline)
                .foregroundStyle(Color.white.opacity(0.55))
                .multilineTextAlignment(.leading)
                .lineSpacing(3)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                beginCountdown()
            } label: {
                Label {
                    Text("Start game")
                        .font(.system(size: 17, weight: .semibold))
                } icon: {
                    Image(systemName: "play.fill")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .contentShape(Rectangle())
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.red)
            .frame(maxWidth: .infinity)
        }
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private func countdownPanel(_ value: Int) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                )
                .frame(height: 160)

            if value == 0 {
                Text("Go!")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.red)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            } else {
                Text("\(value)")
                    .font(.system(size: 72, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.white)
                    .contentTransition(.numericText())
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }
        }
        .frame(minWidth: 0, maxWidth: .infinity)
        .padding(.horizontal, 4)
    }

    private var playingStack: some View {
        VStack(alignment: .leading, spacing: vSpace) {
            SessionTimerBar(elapsed: gameManager.sessionElapsed)
                .padding(.bottom, 2)

            PuzzleCardView(
                title: puzzle.title,
                category: puzzle.category,
                bodyText: puzzle.riddle,
                showTitle: true
            )

            HintsSectionView(puzzle: puzzle)

            SolutionBoxView(solution: puzzle.solution) {
                revealedSolution = true
            }

            if revealedSolution || gameManager.isSolved(puzzle) {
                SolvedCheckInView(puzzle: puzzle)
            }
        }
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
    }

    private func beginCountdown() {
        countdownTask?.cancel()
        Haptics.lightImpact()
        countdownTask = Task { @MainActor in
            for tick in [3, 2, 1, 0] {
                guard !Task.isCancelled else { return }
                withAnimation(AppMotion.spring) {
                    phase = .countingDown(tick)
                }
                Haptics.lightImpact()
                try? await Task.sleep(for: tick == 0 ? .milliseconds(450) : .seconds(1))
            }
            guard !Task.isCancelled else { return }
            Haptics.success()
            withAnimation(AppMotion.spring) {
                phase = .playing
            }
            gameManager.beginSession(with: puzzle)
            gameManager.markViewed(puzzle)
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
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Session duration")
        .accessibilityValue(Text(format(elapsed)))
    }

    private func format(_ interval: TimeInterval) -> String {
        SolveTimeFormat.string(interval)
    }
}

/// Toolbar button that shows whether the story is solved and lets the host undo a mistaken tap.
struct SolvedToggleButton: View {
    @Environment(GameManager.self) private var gameManager
    let puzzle: Puzzle

    var body: some View {
        let solved = gameManager.isSolved(puzzle)
        Button {
            gameManager.toggleSolved(puzzle)
            if gameManager.isSolved(puzzle) {
                Haptics.success()
            } else {
                Haptics.lightImpact()
            }
        } label: {
            Image(systemName: solved ? "checkmark.circle.fill" : "checkmark.circle")
                .foregroundStyle(solved ? Color.green : Color.white)
                .contentTransition(.symbolEffect(.replace))
        }
        .accessibilityLabel(solved ? "Solved. Tap to mark as not solved" : "Mark puzzle as solved")
    }
}

/// Coloured difficulty pill, the same colours as the tutorial legend (green, yellow, red).
struct DifficultyBadge: View {
    let difficulty: Difficulty

    var body: some View {
        Text(label)
            .font(.caption2.weight(.bold))
            .textCase(.uppercase)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill(color.opacity(0.16)))
            .overlay(Capsule().strokeBorder(color.opacity(0.4), lineWidth: 1))
            .accessibilityLabel("Difficulty \(label)")
    }

    private var label: String {
        switch difficulty {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }

    private var color: Color {
        switch difficulty {
        case .easy: return .green
        case .medium: return .yellow
        case .hard: return .red
        }
    }
}

#Preview {
    NavigationStack {
        PuzzleDetailView(puzzle: MockData.puzzles[0])
            .environment(GameManager())
    }
}
