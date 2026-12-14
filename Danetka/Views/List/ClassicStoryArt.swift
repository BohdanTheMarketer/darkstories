import UIKit

/// Maps Classic puzzles to their original story art in the asset catalog.
/// Uses the stable catalog index (part of the puzzle ID), so renaming or reordering stories
/// never mixes up the pictures.
enum ClassicStoryArt {
    private static let illustratedIndices = 1...10

    static func assetName(for puzzle: Puzzle) -> String? {
        guard puzzle.category == .classic else { return nil }
        let index = PuzzleCatalog.catalogIndex(of: puzzle)
        guard illustratedIndices.contains(index) else { return nil }
        return String(format: "ClassicStory%02d", index)
    }
}

/// Picks the picture for any story.
///
/// Per-story art goes in the asset catalog as `Story-<category>-<NN>`, where `<category>` matches the
/// file names in content/stories (classic, dark, funny, logic, mystery, science, crime, everyday, premium)
/// and `<NN>` is the story's `index` there, e.g. `Story-dark-14`. Drop an image set with that name in and
/// the story picks it up; nothing else needs to change. Without one, the old Classic art or the category
/// art is used.
enum StoryArt {
    static func slug(for category: PuzzleCategory) -> String {
        switch category {
        case .classic:        return "classic"
        case .darkStories:    return "dark"
        case .funny:          return "funny"
        case .logic:          return "logic"
        case .mystery:        return "mystery"
        case .science:        return "science"
        case .crime:          return "crime"
        case .everyday:       return "everyday"
        case .premiumStories: return "premium"
        }
    }

    static func ownAssetName(for puzzle: Puzzle) -> String {
        "Story-\(slug(for: puzzle.category))-" + String(format: "%02d", PuzzleCatalog.catalogIndex(of: puzzle))
    }

    private static var existsCache: [String: Bool] = [:]

    private static func assetExists(_ name: String) -> Bool {
        if let known = existsCache[name] { return known }
        let found = UIImage(named: name) != nil
        existsCache[name] = found
        return found
    }

    /// True when the story has its own picture (not the category fallback).
    static func hasOwnArt(_ puzzle: Puzzle) -> Bool {
        assetExists(ownAssetName(for: puzzle)) || ClassicStoryArt.assetName(for: puzzle) != nil
    }

    static func assetName(for puzzle: Puzzle) -> String {
        let own = ownAssetName(for: puzzle)
        if assetExists(own) { return own }
        if let classic = ClassicStoryArt.assetName(for: puzzle) { return classic }
        return puzzle.category.categoryArtAssetName
    }

    /// Picture cards are used for Classic and for any category that has story art.
    static func usesCardLayout(category: PuzzleCategory, puzzles: [Puzzle]) -> Bool {
        category == .classic || puzzles.contains(where: { assetExists(ownAssetName(for: $0)) })
    }
}
