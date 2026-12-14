import Foundation
import Supabase

final class ProgressStore {
    private let defaults: UserDefaults
    private let solvedKey = "solvedPuzzleIds"
    private let viewedKey = "viewedPuzzleIds"
    private let bestTimeKey = "bestSolveSecondsByPuzzle"
    private let starsKey = "bestStarsByPuzzle"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Local read

    func isSolved(id: UUID) -> Bool {
        solvedIds().contains(id)
    }

    func isViewed(id: UUID) -> Bool {
        viewedIds().contains(id)
    }

    // MARK: - Local write + remote sync

    /// Marks a puzzle solved. A solved puzzle always counts as viewed too, locally and remotely.
    func markSolved(id: UUID, userId: UUID? = nil) {
        var set = solvedIds()
        guard !set.contains(id) else { return }
        set.insert(id)
        defaults.set(Array(set.map(\.uuidString)), forKey: solvedKey)
        var viewed = viewedIds()
        if viewed.insert(id).inserted {
            defaults.set(Array(viewed.map(\.uuidString)), forKey: viewedKey)
        }
        if let userId {
            Task { await upsertProgress(puzzleId: id, userId: userId, solved: true, viewed: true) }
        }
    }

    /// Lets a player undo an accidental “solved” tap.
    func unmarkSolved(id: UUID, userId: UUID? = nil) {
        var set = solvedIds()
        guard set.remove(id) != nil else { return }
        defaults.set(Array(set.map(\.uuidString)), forKey: solvedKey)
        if let userId {
            Task { await upsertProgress(puzzleId: id, userId: userId, solved: false, viewed: true) }
        }
    }

    func markViewed(id: UUID, userId: UUID? = nil) {
        var set = viewedIds()
        guard !set.contains(id) else { return }
        set.insert(id)
        defaults.set(Array(set.map(\.uuidString)), forKey: viewedKey)
        if let userId {
            // Never send solved:false for a puzzle that is already solved on this device:
            // the upsert would overwrite the remote solved flag.
            let solved = isSolved(id: id)
            Task { await upsertProgress(puzzleId: id, userId: userId, solved: solved, viewed: true) }
        }
    }

    // MARK: - Solve times (local only)

    func bestSolveTime(id: UUID) -> TimeInterval? {
        bestTimes()[id.uuidString]
    }

    /// Keeps the fastest time. Times under 5 seconds are ignored (a tap, not a real game).
    func recordSolveTime(_ seconds: TimeInterval, id: UUID) {
        guard seconds >= 5 else { return }
        var times = bestTimes()
        if let current = times[id.uuidString], current <= seconds { return }
        times[id.uuidString] = seconds
        defaults.set(times, forKey: bestTimeKey)
    }

    // MARK: - Stars (local only)

    /// Best star rating (1-3) the group earned on this story.
    func bestStars(id: UUID) -> Int? {
        (defaults.dictionary(forKey: starsKey) as? [String: Int])?[id.uuidString]
    }

    func recordStars(_ stars: Int, id: UUID) {
        var all = defaults.dictionary(forKey: starsKey) as? [String: Int] ?? [:]
        if let current = all[id.uuidString], current >= stars { return }
        all[id.uuidString] = min(3, max(1, stars))
        defaults.set(all, forKey: starsKey)
    }

    private func bestTimes() -> [String: Double] {
        defaults.dictionary(forKey: bestTimeKey) as? [String: Double] ?? [:]
    }

    // MARK: - Sync from Supabase on login

    /// Downloads the user's progress from Supabase and merges it with local UserDefaults.
    func syncFromRemote(userId: UUID) async {
        struct ProgressRow: Decodable {
            let puzzleId: UUID
            let solved: Bool
            let viewed: Bool
            enum CodingKeys: String, CodingKey {
                case puzzleId = "puzzle_id"
                case solved
                case viewed
            }
        }
        do {
            let rows: [ProgressRow] = try await SupabaseClient.shared
                .from("puzzle_progress")
                .select("puzzle_id, solved, viewed")
                .eq("user_id", value: userId.uuidString)
                .execute()
                .value

            var solvedSet = solvedIds()
            var viewedSet = viewedIds()
            for row in rows {
                if row.solved { solvedSet.insert(row.puzzleId) }
                if row.viewed { viewedSet.insert(row.puzzleId) }
            }
            defaults.set(Array(solvedSet.map(\.uuidString)), forKey: solvedKey)
            defaults.set(Array(viewedSet.map(\.uuidString)), forKey: viewedKey)
        } catch {
            print("[ProgressStore] syncFromRemote error: \(error)")
        }
    }

    func clearAll() {
        defaults.removeObject(forKey: solvedKey)
        defaults.removeObject(forKey: viewedKey)
        defaults.removeObject(forKey: bestTimeKey)
        defaults.removeObject(forKey: starsKey)
    }

    // MARK: - Private

    private func solvedIds() -> Set<UUID> { idSet(forKey: solvedKey) }
    private func viewedIds() -> Set<UUID> { idSet(forKey: viewedKey) }

    private func idSet(forKey key: String) -> Set<UUID> {
        let strings = defaults.stringArray(forKey: key) ?? []
        return Set(strings.compactMap(UUID.init(uuidString:)))
    }

    private func upsertProgress(puzzleId: UUID, userId: UUID, solved: Bool, viewed: Bool) async {
        struct UpsertRow: Encodable {
            let user_id: String
            let puzzle_id: String
            let solved: Bool
            let viewed: Bool
            let solved_at: String?
        }
        let iso = ISO8601DateFormatter()
        let row = UpsertRow(
            user_id: userId.uuidString,
            puzzle_id: puzzleId.uuidString,
            solved: solved,
            viewed: viewed,
            solved_at: solved ? iso.string(from: Date()) : nil
        )
        do {
            try await SupabaseClient.shared
                .from("puzzle_progress")
                .upsert(row, onConflict: "user_id,puzzle_id")
                .execute()
        } catch {
            print("[ProgressStore] upsertProgress error: \(error)")
        }
    }
}
