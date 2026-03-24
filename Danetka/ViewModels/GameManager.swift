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

    private var tickTimer: Timer?

    init(puzzles: [Puzzle] = MockData.puzzles, progressStore: ProgressStore = ProgressStore()) {
        self.allPuzzles = puzzles
        self.progress = progressStore
    }

    // MARK: - Progress

    func isSolved(_ puzzle: Puzzle) -> Bool {
        progress.isSolved(id: puzzle.id)
    }

    func markSolved(_ puzzle: Puzzle) {
        progress.markSolved(id: puzzle.id, userId: authenticatedUserId)
    }

    func isViewed(_ puzzle: Puzzle) -> Bool {
        progress.isViewed(id: puzzle.id)
    }

    func markViewed(_ puzzle: Puzzle) {
        progress.markViewed(id: puzzle.id, userId: authenticatedUserId)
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

    func beginSession(with puzzle: Puzzle) {
        stopTimer()
        currentPuzzle = puzzle
        sessionStart = Date()
        sessionElapsed = 0
        if discoveredFactIdsByPuzzle[puzzle.id] == nil {
            discoveredFactIdsByPuzzle[puzzle.id] = []
        }
        startTimer()
    }

    func endSession() {
        stopTimer()
        currentPuzzle = nil
        sessionStart = nil
        sessionElapsed = 0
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
