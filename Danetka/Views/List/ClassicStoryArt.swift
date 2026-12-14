import Foundation

/// Maps Classic puzzles to their story art in the asset catalog.
/// Uses the stable catalog index (part of the puzzle ID), so renaming or reordering stories
/// never mixes up the pictures. Classic stories 1–10 have art; newer ones fall back to category art.
enum ClassicStoryArt {
    private static let illustratedIndices = 1...10

    static func assetName(for puzzle: Puzzle) -> String? {
        guard puzzle.category == .classic else { return nil }
        let index = PuzzleCatalog.catalogIndex(of: puzzle)
        guard illustratedIndices.contains(index) else { return nil }
        return String(format: "ClassicStory%02d", index)
    }
}
