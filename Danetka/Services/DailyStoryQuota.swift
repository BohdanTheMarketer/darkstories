import Foundation

/// Tracks how many distinct stories were opened today for free users (max 5). Resets at calendar day change.
@Observable
@MainActor
final class DailyStoryQuota {
    private(set) var calendarDayKey: String
    private(set) var openedPuzzleIds: Set<UUID> = []

    private let dayKeyDefaults = "danetka.dailyQuota.day"
    private let idsKeyDefaults = "danetka.dailyQuota.ids"

    init() {
        calendarDayKey = Self.dayKey(for: Date())
        load()
    }

    /// Premium users are not limited; we do not persist their opens for quota.
    func allowsOpening(puzzleId: UUID, isPremium: Bool) -> Bool {
        refreshCalendarDayIfNeeded()
        if isPremium { return true }
        if openedPuzzleIds.contains(puzzleId) { return true }
        return openedPuzzleIds.count < Self.dailyLimit
    }

    /// Call when navigating into a story (detail or host). No-op for premium or repeat opens.
    func recordOpen(puzzleId: UUID, isPremium: Bool) {
        refreshCalendarDayIfNeeded()
        guard !isPremium else { return }
        guard !openedPuzzleIds.contains(puzzleId) else { return }
        openedPuzzleIds.insert(puzzleId)
        persist()
    }

    static let dailyLimit = 5

    /// Free opens left today. Read-only (no state change), so it is safe to use while drawing a view.
    var opensLeftToday: Int {
        if Self.dayKey(for: Date()) != calendarDayKey { return Self.dailyLimit }
        return max(0, Self.dailyLimit - openedPuzzleIds.count)
    }

    var opensUsedToday: Int {
        refreshCalendarDayIfNeeded()
        return openedPuzzleIds.count
    }

    private func refreshCalendarDayIfNeeded() {
        let today = Self.dayKey(for: Date())
        guard today != calendarDayKey else { return }
        calendarDayKey = today
        openedPuzzleIds = []
        persist()
    }

    private func load() {
        let storedDay = UserDefaults.standard.string(forKey: dayKeyDefaults) ?? calendarDayKey
        let today = Self.dayKey(for: Date())
        if storedDay != today {
            calendarDayKey = today
            openedPuzzleIds = []
            persist()
            return
        }
        calendarDayKey = storedDay
        let strings = UserDefaults.standard.stringArray(forKey: idsKeyDefaults) ?? []
        openedPuzzleIds = Set(strings.compactMap { UUID(uuidString: $0) })
    }

    private func persist() {
        UserDefaults.standard.set(calendarDayKey, forKey: dayKeyDefaults)
        UserDefaults.standard.set(openedPuzzleIds.map(\.uuidString), forKey: idsKeyDefaults)
    }

    private static func dayKey(for date: Date) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = .current
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
