import Foundation

enum PuzzleCategory: String, CaseIterable, Identifiable, Codable, Hashable {
    case classic        = "Classic"
    case darkStories    = "Dark Stories"
    case funny          = "Funny"
    case logic          = "Logic"
    case mystery        = "Mystery"
    case science        = "Science"
    case crime          = "Crime"
    case everyday       = "Everyday"
    case premiumStories = "Premium Stories"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .classic:        return "book.closed.fill"
        case .darkStories:    return "moon.stars.fill"
        case .funny:          return "theatermasks.fill"
        case .logic:          return "brain.head.profile"
        case .mystery:        return "eye.fill"
        case .science:        return "atom"
        case .crime:          return "shield.lefthalf.filled"
        case .everyday:       return "house.fill"
        case .premiumStories: return "wand.and.stars"
        }
    }

    /// Asset catalog name for the category hero illustration.
    var categoryArtAssetName: String {
        switch self {
        case .classic:        return "CategoryClassic"
        case .darkStories:    return "CategoryDarkStories"
        case .funny:          return "CategoryFunny"
        case .logic:          return "CategoryLogic"
        case .mystery:        return "CategoryMystery"
        case .science:        return "CategoryScience"
        case .crime:          return "CategoryCrime"
        case .everyday:       return "CategoryEveryday"
        case .premiumStories: return "CategoryPremiumStories"
        }
    }

    var isPremium: Bool { self == .premiumStories }
}

enum Difficulty: String, CaseIterable, Codable, Hashable {
    case easy   = "Easy"
    case medium = "Medium"
    case hard   = "Hard"
}

struct KeyFact: Identifiable, Hashable, Codable {
    let id: UUID
    let text: String
}

struct Puzzle: Identifiable, Hashable, Codable {
    let id: UUID
    let title: String
    let category: PuzzleCategory
    let riddle: String
    let solution: String
    let difficulty: Difficulty
    let keyFacts: [KeyFact]
    /// Three host-facing hints, mildest to stronger (same order players might receive).
    let hints: [String]
}
