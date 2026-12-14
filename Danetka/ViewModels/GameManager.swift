import Foundation
import Supabase

/// What the host answered to one question during a game.
enum HostAnswer: String, Hashable {
    case yes
    case no
    case irrelevant
}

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

    /// Answers the host gave in the running game, in order (drives the question counter and the answer trail).
    private(set) var answersByPuzzle: [UUID: [HostAnswer]] = [:]
    /// Hints opened in the running game. Each one costs a star.
    private(set) var hintsUsedByPuzzle: [UUID: Int] = [:]

    /// Real play counts from the backend. Empty (and hidden in the UI) until enough games are recorded.
    let playStats = StoryPlayStats()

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
            progress.recordStars(starsEarned(for: puzzle), id: puzzle.id)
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

    func bestStars(_ puzzle: Puzzle) -> Int? {
        _ = progressVersion
        return progress.bestStars(id: puzzle.id)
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

    /// The story to offer after this one: the next open, unsolved story in the same category,
    /// then any open, unsolved story elsewhere. Nil when everything open is solved.
    func nextStory(after puzzle: Puzzle, isPremiumUser: Bool) -> Puzzle? {
        func playable(_ p: Puzzle) -> Bool {
            p.id != puzzle.id && !isSolved(p)
                && isFreemiumUnlocked(puzzle: p, category: p.category, isPremiumUser: isPremiumUser)
        }
        let same = puzzles(in: puzzle.category)
        if let index = same.firstIndex(where: { $0.id == puzzle.id }) {
            let after = same[(index + 1)...] + same[..<index]
            if let next = after.first(where: playable) { return next }
        }
        return allPuzzles.first(where: playable)
    }

    /// Free stories the player has not solved yet, across all categories.
    func freeStoriesLeft(isPremiumUser: Bool) -> Int {
        allPuzzles.filter {
            !isSolved($0) && isFreemiumUnlocked(puzzle: $0, category: $0.category, isPremiumUser: isPremiumUser)
        }.count
    }

    // MARK: - Host answers, hints and stars

    func recordAnswer(_ answer: HostAnswer, for puzzle: Puzzle) {
        answersByPuzzle[puzzle.id, default: []].append(answer)
    }

    func undoLastAnswer(for puzzle: Puzzle) {
        guard var list = answersByPuzzle[puzzle.id], !list.isEmpty else { return }
        list.removeLast()
        answersByPuzzle[puzzle.id] = list
    }

    func answers(for puzzle: Puzzle) -> [HostAnswer] {
        answersByPuzzle[puzzle.id] ?? []
    }

    func useHint(for puzzle: Puzzle) {
        hintsUsedByPuzzle[puzzle.id, default: 0] += 1
    }

    func hintsUsed(for puzzle: Puzzle) -> Int {
        hintsUsedByPuzzle[puzzle.id] ?? 0
    }

    /// 3 stars without hints, one star less per hint, never below 1.
    func starsEarned(for puzzle: Puzzle) -> Int {
        max(1, 3 - hintsUsed(for: puzzle))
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
            answersByPuzzle[puzzle.id] = []
            hintsUsedByPuzzle[puzzle.id] = 0
            playStats.recordPlay(puzzle)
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
        answersByPuzzle[puzzle.id] = []
        hintsUsedByPuzzle[puzzle.id] = 0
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

/// "How many people played" numbers, read from Supabase (migration 002_story_play_counts.sql).
/// Every game start is recorded without any user or device id. Numbers are shown only once they pass
/// a minimum, so the app never shows invented or embarrassing counts; until then the UI hides them.
@Observable
final class StoryPlayStats {
    /// A category shows its count once this many games were played in it.
    static let categoryMinimum = 25
    /// A single story shows its count once this many games were played.
    static let storyMinimum = 10

    private(set) var playsByPuzzle: [UUID: Int] = [:]
    private(set) var playsByCategory: [String: Int] = [:]
    private var lastRefresh: Date?

    func plays(in category: PuzzleCategory) -> Int? {
        let n = playsByCategory[category.rawValue] ?? 0
        return n >= Self.categoryMinimum ? n : nil
    }

    func plays(of puzzle: Puzzle) -> Int? {
        let n = playsByPuzzle[puzzle.id] ?? 0
        return n >= Self.storyMinimum ? n : nil
    }

    /// Total across categories, shown only when at least one category passes its minimum.
    var totalPlays: Int? {
        let n = playsByCategory.values.reduce(0, +)
        return n >= Self.categoryMinimum ? n : nil
    }

    /// Short form for pills: 950, 1.2K, 12K.
    static func short(_ n: Int) -> String {
        if n < 1_000 { return "\(n)" }
        if n < 10_000 { return String(format: "%.1fK", Double(n) / 1_000).replacingOccurrences(of: ".0K", with: "K") }
        return "\(n / 1_000)K"
    }

    /// Loads the totals at most once every 10 minutes.
    func refresh() async {
        if let lastRefresh, Date().timeIntervalSince(lastRefresh) < 600 { return }
        struct Row: Decodable {
            let puzzle_id: UUID
            let category: String
            let plays: Int
        }
        do {
            let rows: [Row] = try await SupabaseClient.shared
                .rpc("story_play_counts")
                .execute()
                .value
            var byPuzzle: [UUID: Int] = [:]
            var byCategory: [String: Int] = [:]
            for row in rows {
                byPuzzle[row.puzzle_id] = row.plays
                byCategory[row.category, default: 0] += row.plays
            }
            await MainActor.run {
                playsByPuzzle = byPuzzle
                playsByCategory = byCategory
                lastRefresh = Date()
            }
        } catch {
            // Migration not applied yet, or offline: counters stay hidden.
            print("[StoryPlayStats] refresh error: \(error)")
        }
    }

    func recordPlay(_ puzzle: Puzzle) {
        struct Params: Encodable, Sendable {
            let p_puzzle_id: String
            let p_category: String
        }
        let params = Params(p_puzzle_id: puzzle.id.uuidString, p_category: puzzle.category.rawValue)
        Task {
            do {
                try await SupabaseClient.shared
                    .rpc("record_story_play", params: params)
                    .execute()
            } catch {
                print("[StoryPlayStats] recordPlay error: \(error)")
            }
        }
    }
}
