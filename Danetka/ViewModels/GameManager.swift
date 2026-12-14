import Foundation

@Observable
final class GameManager {
    private(set) var allPuzzles: [Puzzle]
    private let progress: ProgressStore

    var currentPuzzle: Puzzle?
    private(set) var sessionStart: Date?
    private(set) var sessionElapsed: TimeInterval = 0

    /// Authenticated user ID forwarded to ProgressStore for remote sync.
    var authenticatedUserId: UUID?

    /// Per-puzzle discovered key-fact IDs for the active hosting session.
    private(set) var discoveredFactIdsByPuzzle: [UUID: Set<UUID>] = [:]

    /// When each puzzle's game started. Kept when the player moves between the puzzle and
    /// host screens, so the timer keeps running instead of stopping or restarting at zero.
    private var sessionStarts: [UUID: Date] = [:]

    /// A game left open longer than this starts over at zero.
    private let sessionResumeLimit: TimeInterval = 3 * 60 * 60

    /// Bumped on every progress change. Progress lives in UserDefaults, which SwiftUI can't observe,
    /// so reading this in the progress getters makes views refresh when a puzzle is solved.
    private var progressVersion = 0

    private var tickTimer: Timer?

    init(puzzles: [Puzzle] = MockData.puzzles, progressStore: ProgressStore = ProgressStore()) {
        self.allPuzzles = puzzles
        self.progress = progressStore
    }

    // MARK: - Progress

    func isSolved(_ puzzle: Puzzle) -> Bool {
        _ = progressVersion
        return progress.isSolved(id: puzzle.id)
    }

    /// Marks the puzzle solved and, if a game is running for it, saves the time and closes the game.
    func markSolved(_ puzzle: Puzzle) {
        if let start = sessionStarts[puzzle.id] {
            progress.recordSolveTime(Date().timeIntervalSince(start), id: puzzle.id)
            sessionStarts[puzzle.id] = nil
            if currentPuzzle?.id == puzzle.id {
                stopTimer()
                sessionElapsed = Date().timeIntervalSince(start)
            }
        }
        progress.markSolved(id: puzzle.id, userId: authenticatedUserId)
        progressVersion += 1
    }

    func unmarkSolved(_ puzzle: Puzzle) {
        progress.unmarkSolved(id: puzzle.id, userId: authenticatedUserId)
        progressVersion += 1
    }

    func toggleSolved(_ puzzle: Puzzle) {
        if isSolved(puzzle) {
            unmarkSolved(puzzle)
        } else {
            markSolved(puzzle)
        }
    }

    func isViewed(_ puzzle: Puzzle) -> Bool {
        _ = progressVersion
        return progress.isViewed(id: puzzle.id)
    }

    func markViewed(_ puzzle: Puzzle) {
        progress.markViewed(id: puzzle.id, userId: authenticatedUserId)
        progressVersion += 1
    }

    func bestSolveTime(_ puzzle: Puzzle) -> TimeInterval? {
        _ = progressVersion
        return progress.bestSolveTime(id: puzzle.id)
    }

    /// Stable pick for the day: the same story for everyone on the same date, rotating through free stories.
    var storyOfTheDay: Puzzle? {
        let candidates = PuzzleCategory.allCases
            .filter { !$0.isPremium }
            .flatMap { puzzles(in: $0).prefix(AppConfig.freeStoriesPerCategory) }
        guard !candidates.isEmpty else { return nil }
        let day = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0
        return candidates[day % candidates.count]
    }

    // MARK: - Progress stats for ProfileView

    var totalSolvedCount: Int {
        allPuzzles.filter { isSolved($0) }.count
    }

    var totalPuzzleCount: Int {
        allPuzzles.count
    }

    func solvedCount(in category: PuzzleCategory) -> Int {
        puzzles(in: category).filter { isSolved($0) }.count
    }

    func puzzleCount(in category: PuzzleCategory) -> Int {
        puzzles(in: category).count
    }

    // MARK: - Filtering

    func puzzles(in category: PuzzleCategory) -> [Puzzle] {
        allPuzzles.filter { $0.category == category }
    }

    func filteredPuzzles(
        category: PuzzleCategory,
        difficulty: Difficulty?,
        unsolvedOnly: Bool
    ) -> [Puzzle] {
        var list = puzzles(in: category)
        if let difficulty {
            list = list.filter { $0.difficulty == difficulty }
        }
        if unsolvedOnly {
            list = list.filter { !isSolved($0) }
        }
        return list
    }

    /// Whether this puzzle can be opened without a subscription (first N in category order). Premium category is never free.
    func isFreemiumUnlocked(puzzle: Puzzle, category: PuzzleCategory, isPremiumUser: Bool) -> Bool {
        if isPremiumUser { return true }
        if category == .premiumStories { return false }
        let freeIds = Set(puzzles(in: category).prefix(AppConfig.freeStoriesPerCategory).map(\.id))
        return freeIds.contains(puzzle.id)
    }

    // MARK: - Session

    /// Starts the game timer for a puzzle, or resumes it if a game for that puzzle is already running.
    func beginSession(with puzzle: Puzzle) {
        stopTimer()
        currentPuzzle = puzzle
        let now = Date()
        let start: Date
        if let existing = sessionStarts[puzzle.id], now.timeIntervalSince(existing) < sessionResumeLimit {
            start = existing
        } else {
            start = now
            discoveredFactIdsByPuzzle[puzzle.id] = []
        }
        sessionStarts[puzzle.id] = start
        sessionStart = start
        sessionElapsed = now.timeIntervalSince(start)
        if discoveredFactIdsByPuzzle[puzzle.id] == nil {
            discoveredFactIdsByPuzzle[puzzle.id] = []
        }
        startTimer()
    }

    /// Whether a game for this puzzle was started and not finished (used to resume after navigation).
    func hasRunningSession(for puzzle: Puzzle) -> Bool {
        guard let start = sessionStarts[puzzle.id] else { return false }
        return Date().timeIntervalSince(start) < sessionResumeLimit
    }

    /// Stops the visible timer when a screen goes away. The game itself stays open, so coming back resumes it.
    func endSession() {
        stopTimer()
        currentPuzzle = nil
        sessionStart = nil
        sessionElapsed = 0
    }

    /// Throws away a running game, e.g. when the player wants to play the story again from zero.
    func resetSession(for puzzle: Puzzle) {
        sessionStarts[puzzle.id] = nil
        discoveredFactIdsByPuzzle[puzzle.id] = []
        if currentPuzzle?.id == puzzle.id {
            endSession()
        }
    }

    func discoveredFactCount(for puzzle: Puzzle) -> Int {
        discoveredFactIdsByPuzzle[puzzle.id]?.count ?? 0
    }

    func toggleFactDiscovered(puzzleId: UUID, factId: UUID) {
        var set = discoveredFactIdsByPuzzle[puzzleId] ?? []
        if set.contains(factId) {
            set.remove(factId)
        } else {
            set.insert(factId)
        }
        discoveredFactIdsByPuzzle[puzzleId] = set
        Haptics.lightImpact()
    }

    func isFactDiscovered(puzzleId: UUID, factId: UUID) -> Bool {
        discoveredFactIdsByPuzzle[puzzleId]?.contains(factId) ?? false
    }

    // MARK: - Remote sync

    func syncProgress(userId: UUID) async {
        authenticatedUserId = userId
        await progress.syncFromRemote(userId: userId)
        progressVersion += 1
    }

    // MARK: - Timer

    private func startTimer() {
        tickTimer?.invalidate()
        tickTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, let start = self.sessionStart else { return }
            self.sessionElapsed = Date().timeIntervalSince(start)
        }
        tickTimer?.tolerance = 0.2
        if let tickTimer {
            RunLoop.main.add(tickTimer, forMode: .common)
        }
    }

    private func stopTimer() {
        tickTimer?.invalidate()
        tickTimer = nil
    }
}
