import Foundation

/// Maps Classic catalog puzzles to cropped story art in the asset catalog (order matches `PuzzleCatalog.classic`).
enum ClassicStoryArt {
    private static let titlesInOrder: [String] = [
        "The Man in the Elevator",
        "The Car in the Desert",
        "The Cabin in the Woods",
        "The Restaurant Order",
        "The Broken Match",
        "The Light Goes Off",
        "The Picture and the Gun",
        "The Arm in the Grave",
        "Sunday Stroll",
        "The Sound of Silence",
    ]

    static func assetName(for puzzle: Puzzle) -> String? {
        guard puzzle.category == .classic else { return nil }
        guard let idx = titlesInOrder.firstIndex(of: puzzle.title) else { return nil }
        return String(format: "ClassicStory%02d", idx + 1)
    }
}
