import SwiftUI

/// The whole game on one screen: the case file, a 3-2-1 start, then the host's answer pad,
/// clues, hints (each costs a star), the hidden answer and a result with stars and the next story.
struct PuzzleDetailView: View {
    @Environment(GameManager.self) private var gameManager
    @Environment(PaymentService.self) private var paymentService
    @Environment(UserService.self) private var userService
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let puzzle: Puzzle

    @State private var phase: DetailPhase = .ready
    @State private var countdownTask: Task<Void, Never>?
    @State private var revealedSolution = false
    @State private var outcome: GameOutcome?
    @State private var nextStoryToOpen: Puzzle?
    @State private var showPaywall = false
    @State private var narrator = RiddleNarrator()

    private var hPad: CGFloat {
        let base = AppLayout.horizontalPadding(sizeClass: horizontalSizeClass)
        return horizontalSizeClass == .compact ? max(base, 20) : max(base, 24)
    }

    private var vSpace: CGFloat {
        AppLayout.sectionSpacing(sizeClass: horizontalSizeClass)
    }

    private var isPremium: Bool {
        paymentService.isPremium || userService.isPremium
    }

    private enum DetailPhase: Equatable {
        case ready
        case countingDown(Int)
        case playing
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: vSpace) {
                    StoryHeroImageView(puzzle: puzzle, height: phase == .playing ? 180 : 250)
                        .animation(AppMotion.spring, value: phase)

                    Group {
                        switch phase {
                        case .ready:
                            caseFile
                                .transition(.opacity.combined(with: .move(edge: .bottom)))
                        case .countingDown(let n):
                            countdownPanel(n)
                                .transition(.scale.combined(with: .opacity))
                        case .playing:
                            playingStack(proxy: proxy)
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
        }
        .background(ScreenBackground(assetName: phase == .playing ? "BgGame" : "BgStory", scrim: 0.55))
        .navigationTitle(puzzle.category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.black.opacity(0.92), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .navigationDestination(item: $nextStoryToOpen) { next in
            PuzzleDetailView(puzzle: next)
        }
        .sheet(isPresented: $showPaywall) {
            PaymentPopupView()
        }
        .onAppear {
            // Reopening a story mid-game keeps the same timer, questions and hints.
            if gameManager.hasRunningSession(for: puzzle) {
                phase = .playing
                gameManager.beginSession(with: puzzle)
            }
        }
        .onDisappear {
            countdownTask?.cancel()
            countdownTask = nil
            narrator.stop()
            if phase == .playing {
                gameManager.endSession()
            }
        }
    }

    // MARK: - Before the game

    private var caseFile: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(puzzle.title)
                .font(.system(.title, design: .serif).weight(.bold))
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                DifficultyBadge(difficulty: puzzle.difficulty)
                if let stars = gameManager.bestStars(puzzle) {
                    StarRow(filled: stars, size: 12)
                } else if gameManager.isSolved(puzzle) {
                    Label("Solved", systemImage: "checkmark.seal.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(GameColors.yes)
                }
                if let best = gameManager.bestSolveTime(puzzle) {
                    Label(SolveTimeFormat.string(best), systemImage: "stopwatch")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.white.opacity(0.6))
                        .accessibilityLabel("Best time \(SolveTimeFormat.string(best))")
                }
                Spacer(minLength: 0)
            }

            if let plays = gameManager.playStats.plays(of: puzzle) {
                HStack(spacing: 8) {
                    GameIcon(name: "IconPlayers", size: 22)
                    Text("Played \(StoryPlayStats.short(plays)) times")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.white.opacity(0.8))
                }
            }

            HStack(spacing: 10) {
                howToStep(icon: "IconPlayers", text: "One host, the rest ask")
                howToStep(icon: "IconQuestion", text: "Only yes-or-no questions")
                howToStep(icon: "IconStreak", text: "No hints = 3 stars")
            }

            Button {
                beginCountdown()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "play.fill")
                    Text(gameManager.isSolved(puzzle) ? "Play again" : "Open the case")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .foregroundStyle(Color.white)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(LinearGradient(colors: [GameColors.no, Color(red: 0.6, green: 0.08, blue: 0.12)],
                                             startPoint: .top, endPoint: .bottom))
                )
                .shadow(color: GameColors.no.opacity(0.45), radius: 16, y: 8)
            }
            .danetkaPressScale()
            .accessibilityHint("Starts a 3, 2, 1 countdown and the game timer")
        }
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
    }

    private func howToStep(icon: String, text: String) -> some View {
        VStack(spacing: 6) {
            GameIcon(name: icon, size: 34)
            Text(text)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Color.white.opacity(0.75))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .padding(.horizontal, 6)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.black.opacity(0.4)))
    }

    private func countdownPanel(_ value: Int) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.black.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                )
                .frame(height: 180)

            VStack(spacing: 6) {
                Text(value == 0 ? "Go!" : "\(value)")
                    .font(.system(size: value == 0 ? 60 : 84, weight: .heavy, design: .rounded))
                    .foregroundStyle(value == 0 ? GameColors.yes : Color.white)
                    .contentTransition(.numericText())
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text("Host, read the riddle aloud")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.6))
            }
        }
        .frame(minWidth: 0, maxWidth: .infinity)
    }

    // MARK: - During the game

    private func playingStack(proxy: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: vSpace) {
            GameHUD(
                elapsed: gameManager.sessionElapsed,
                questions: gameManager.answers(for: puzzle).count,
                stars: gameManager.starsEarned(for: puzzle)
            )

            riddleCard

            HostAnswerPad(puzzle: puzzle)

            if !puzzle.keyFacts.isEmpty {
                FactTrackerView(puzzle: puzzle)
            }

            HintsSectionView(puzzle: puzzle)

            SolutionBoxView(solution: puzzle.solution) {
                revealedSolution = true
            }

            if revealedSolution && outcome == nil {
                outcomeQuestion
                    .id("outcome")
                    .onAppear {
                        withAnimation(AppMotion.spring) { proxy.scrollTo("outcome", anchor: .bottom) }
                    }
            }

            if let outcome {
                GameResultCard(
                    puzzle: puzzle,
                    outcome: outcome,
                    nextStory: gameManager.nextStory(after: puzzle, isPremiumUser: isPremium),
                    onNext: { next in
                        nextStoryToOpen = next
                    },
                    onUnlock: {
                        showPaywall = true
                    },
                    onPlayAgain: playAgain,
                    onUndoSolved: {
                        gameManager.unmarkSolved(puzzle)
                        withAnimation(AppMotion.spring) { self.outcome = .notSolved }
                    }
                )
                .id("result")
                .onAppear {
                    withAnimation(AppMotion.spring) { proxy.scrollTo("result", anchor: .top) }
                }
            }
        }
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
    }

    private var riddleCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                GameIcon(name: puzzle.category.iconAssetName, size: 22)
                Text("The riddle")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.7))
                Spacer(minLength: 0)
                Button {
                    if narrator.isSpeaking {
                        narrator.stop()
                    } else {
                        narrator.speakRiddle(title: puzzle.title, body: puzzle.riddle)
                    }
                    Haptics.lightImpact()
                } label: {
                    Label(narrator.isSpeaking ? "Stop" : "Read aloud",
                          systemImage: narrator.isSpeaking ? "stop.fill" : "speaker.wave.2.fill")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.white.opacity(0.12)))
                        .foregroundStyle(Color.white)
                }
                .buttonStyle(.plain)
            }
            Text(puzzle.riddle)
                .font(.system(.title3, design: .serif))
                .foregroundStyle(Color.white.opacity(0.95))
                .lineSpacing(5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppLayout.cardPadding(sizeClass: horizontalSizeClass))
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
    }

    private var outcomeQuestion: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Did your group crack it?")
                .font(.headline)
                .foregroundStyle(Color.white)
            HStack(spacing: 10) {
                Button {
                    gameManager.markSolved(puzzle)
                    Haptics.success()
                    withAnimation(AppMotion.spring) { outcome = .solved }
                } label: {
                    Label("We cracked it", systemImage: "checkmark")
                        .font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(GameColors.yes)

                Button {
                    Haptics.lightImpact()
                    withAnimation(AppMotion.spring) { outcome = .notSolved }
                } label: {
                    Text("Not this time")
                        .font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
                .tint(Color.white)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.black.opacity(0.5)))
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }

    private func playAgain() {
        narrator.stop()
        gameManager.resetSession(for: puzzle)
        withAnimation(AppMotion.spring) {
            outcome = nil
            revealedSolution = false
            phase = .ready
        }
    }

    private func beginCountdown() {
        countdownTask?.cancel()
        Haptics.lightImpact()
        outcome = nil
        revealedSolution = false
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

enum GameOutcome: Equatable {
    case solved
    case notSolved
}

// MARK: - HUD

/// Timer, question count and the stars still in play, pinned above the riddle.
private struct GameHUD: View {
    let elapsed: TimeInterval
    let questions: Int
    let stars: Int

    var body: some View {
        HStack(spacing: 10) {
            hudItem(icon: "IconTimer", value: SolveTimeFormat.string(elapsed), label: "Time")
            hudItem(icon: "IconQuestion", value: "\(questions)", label: "Questions")
            VStack(spacing: 4) {
                StarRow(filled: stars, size: 15)
                    .animation(AppMotion.spring, value: stars)
                Text("Stars")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.55))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.black.opacity(0.5)))
        }
    }

    private func hudItem(icon: String, value: String, label: String) -> some View {
        HStack(spacing: 8) {
            GameIcon(name: icon, size: 26)
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(.system(.headline, design: .rounded).monospacedDigit())
                    .foregroundStyle(Color.white)
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(label)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.55))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.black.opacity(0.5)))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Answer pad

/// The host taps the answer they give out loud. It counts questions, shows the last answers as a trail
/// and nudges the group with a hint offer every 10 questions.
private struct HostAnswerPad: View {
    @Environment(GameManager.self) private var gameManager
    let puzzle: Puzzle

    @State private var lastTapped: HostAnswer?

    private var answers: [HostAnswer] { gameManager.answers(for: puzzle) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Host: tap your answer")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.7))
                Spacer(minLength: 0)
                if !answers.isEmpty {
                    Button {
                        withAnimation(AppMotion.spring) { gameManager.undoLastAnswer(for: puzzle) }
                        Haptics.lightImpact()
                    } label: {
                        Label("Undo", systemImage: "arrow.uturn.backward")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.white.opacity(0.7))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 10) {
                answerButton(.yes, title: "YES", color: GameColors.yes)
                answerButton(.no, title: "NO", color: GameColors.no)
            }
            answerButton(.irrelevant, title: "Doesn't matter", color: GameColors.irrelevant, compact: true)

            if !answers.isEmpty {
                answerTrail
            }

            if let nudge {
                HStack(spacing: 10) {
                    GameIcon(name: "IconHint", size: 26)
                    Text(nudge)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.white.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(GameColors.gold.opacity(0.14)))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.5))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color.white.opacity(0.1), lineWidth: 1))
        )
        .animation(AppMotion.spring, value: answers.count)
    }

    /// A light push at 10, 20, 30… questions, so a stuck group knows a hint is there.
    private var nudge: String? {
        let n = answers.count
        guard n >= 10, n % 10 < 3 else { return nil }
        let yesCount = answers.filter { $0 == .yes }.count
        return "\(n) questions, \(yesCount) yes so far. Stuck? A hint costs one star."
    }

    private func answerButton(_ answer: HostAnswer, title: String, color: Color, compact: Bool = false) -> some View {
        Button {
            gameManager.recordAnswer(answer, for: puzzle)
            lastTapped = answer
            if answer == .yes { Haptics.success() } else { Haptics.lightImpact() }
        } label: {
            Text(title)
                .font(.system(size: compact ? 16 : 24, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, compact ? 12 : 20)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(color.opacity(compact ? 0.35 : 0.85))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
                        )
                )
                .shadow(color: color.opacity(compact ? 0 : 0.45), radius: 10, y: 5)
                .scaleEffect(lastTapped == answer ? 1.0 : 0.98)
        }
        .danetkaPressScale()
        .accessibilityLabel("Answer \(title)")
        .accessibilityValue("\(answers.filter { $0 == answer }.count) times")
    }

    private var answerTrail: some View {
        let recent = Array(answers.suffix(18).enumerated())
        return HStack(spacing: 5) {
            ForEach(recent, id: \.offset) { _, answer in
                Circle()
                    .fill(color(for: answer))
                    .frame(width: 10, height: 10)
                    .transition(.scale.combined(with: .opacity))
            }
            Spacer(minLength: 0)
            Text("\(answers.count) asked")
                .font(.caption2.weight(.semibold).monospacedDigit())
                .foregroundStyle(Color.white.opacity(0.55))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(answers.count) questions asked")
    }

    private func color(for answer: HostAnswer) -> Color {
        switch answer {
        case .yes: return GameColors.yes
        case .no: return GameColors.no
        case .irrelevant: return GameColors.irrelevant
        }
    }
}

// MARK: - Result

/// End of a game: the girl celebrating (or shrugging), stars, time and questions, and the next story right away.
private struct GameResultCard: View {
    @Environment(GameManager.self) private var gameManager
    let puzzle: Puzzle
    let outcome: GameOutcome
    let nextStory: Puzzle?
    let onNext: (Puzzle) -> Void
    let onUnlock: () -> Void
    let onPlayAgain: () -> Void
    let onUndoSolved: () -> Void

    @State private var shownStars = 0

    private var solved: Bool { outcome == .solved }
    private var earned: Int { gameManager.starsEarned(for: puzzle) }

    var body: some View {
        VStack(spacing: 14) {
            Image(solved ? "IllusSolved" : "IllusNotSolved")
                .resizable()
                .scaledToFill()
                .frame(height: 200)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityHidden(true)

            Text(solved ? "Case closed!" : "This one stays a mystery")
                .font(.system(.title2, design: .rounded).weight(.heavy))
                .foregroundStyle(Color.white)
                .multilineTextAlignment(.center)

            if solved {
                StarRow(filled: shownStars, size: 30)
                    .onAppear { animateStars() }
            }

            HStack(spacing: 18) {
                stat(icon: "IconTimer", value: SolveTimeFormat.string(gameManager.bestSolveTime(puzzle) ?? gameManager.sessionElapsed),
                     label: solved ? "Best time" : "Time")
                stat(icon: "IconQuestion", value: "\(gameManager.answers(for: puzzle).count)", label: "Questions")
                stat(icon: "IconHint", value: "\(gameManager.hintsUsed(for: puzzle))", label: "Hints")
            }

            if let nextStory {
                Button {
                    Haptics.lightImpact()
                    onNext(nextStory)
                } label: {
                    HStack(spacing: 12) {
                        Image(StoryArt.assetName(for: nextStory))
                            .resizable()
                            .scaledToFill()
                            .frame(width: 64, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Next story")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Color.white.opacity(0.8))
                            Text(nextStory.title)
                                .font(.headline)
                                .foregroundStyle(Color.white)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.headline)
                    }
                    .foregroundStyle(Color.white)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(GameColors.no))
                }
                .danetkaPressScale()
            } else {
                Button {
                    onUnlock()
                } label: {
                    HStack(spacing: 10) {
                        GameIcon(name: "IconCrown", size: 26)
                        Text("Unlock every story")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(Color.black)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(GameColors.gold))
                }
                .danetkaPressScale()
            }

            HStack {
                Button("Play again", action: onPlayAgain)
                Spacer()
                if solved {
                    Button("Not solved after all", action: onUndoSolved)
                }
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Color.white.opacity(0.6))
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.black.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder((solved ? GameColors.yes : GameColors.no).opacity(0.45), lineWidth: 1)
                )
        )
        .transition(.scale(scale: 0.95).combined(with: .opacity))
    }

    private func stat(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            GameIcon(name: icon, size: 28)
            Text(value)
                .font(.system(.headline, design: .rounded).monospacedDigit())
                .foregroundStyle(Color.white)
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Color.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    /// Stars pop in one by one, with a tap of haptics each.
    private func animateStars() {
        shownStars = 0
        Task { @MainActor in
            for i in 1...max(1, earned) {
                try? await Task.sleep(for: .milliseconds(320))
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { shownStars = i }
                Haptics.lightImpact()
            }
        }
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
            .environment(PaymentService())
            .environment(UserService())
    }
}
