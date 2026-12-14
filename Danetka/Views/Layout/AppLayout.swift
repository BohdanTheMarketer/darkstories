import SwiftUI

/// Shared spacing for readable, non-overlapping layouts on all iPhone widths.
enum AppLayout {
    static func horizontalPadding(sizeClass: UserInterfaceSizeClass?) -> CGFloat {
        sizeClass == .compact ? 16 : 20
    }

    static func sectionSpacing(sizeClass: UserInterfaceSizeClass?) -> CGFloat {
        sizeClass == .compact ? 16 : 20
    }

    static func cardPadding(sizeClass: UserInterfaceSizeClass?) -> CGFloat {
        sizeClass == .compact ? 14 : 20
    }

    static func categoryHeroHeight(sizeClass: UserInterfaceSizeClass?) -> CGFloat {
        sizeClass == .compact ? 100 : 112
    }
}

// MARK: - Shared game visuals

/// Brand colours taken from the logo: the YES green, the NO red and the gold of the icons.
enum GameColors {
    static let yes = Color(red: 0.20, green: 0.78, blue: 0.42)
    static let no = Color(red: 0.93, green: 0.26, blue: 0.27)
    static let gold = Color(red: 1.0, green: 0.82, blue: 0.38)
    static let irrelevant = Color(red: 0.62, green: 0.60, blue: 0.70)
}

/// Full-screen illustrated background (BgHome, BgStory, BgGame…) with a dark scrim so text stays readable.
struct ScreenBackground: View {
    let assetName: String
    var scrim: Double = 0.6
    /// Softens the art so text and cards stand out from it.
    var blur: CGFloat = 6

    var body: some View {
        // The image sits in an overlay so it never makes the parent wider than the screen.
        Color.black
            .overlay {
                Image(assetName)
                    .resizable()
                    .scaledToFill()
                    .blur(radius: blur, opaque: true)
                    .accessibilityHidden(true)
            }
            .overlay { Color.black.opacity(scrim) }
            .clipped()
            .ignoresSafeArea()
    }
}

/// One of the illustrated icons from the asset catalog (IconTimer, IconHint…), sized like a symbol.
struct GameIcon: View {
    let name: String
    var size: CGFloat = 22

    var body: some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Three stars; `filled` of them are gold. Used for a story's rating and the live game score.
struct StarRow: View {
    let filled: Int
    var size: CGFloat = 14

    var body: some View {
        HStack(spacing: size * 0.18) {
            ForEach(0..<3, id: \.self) { i in
                Image(systemName: i < filled ? "star.fill" : "star")
                    .font(.system(size: size, weight: .bold))
                    .foregroundStyle(i < filled ? GameColors.gold : Color.white.opacity(0.3))
                    .contentTransition(.symbolEffect(.replace))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(filled) of 3 stars")
    }
}

extension PuzzleCategory {
    /// Illustrated icon for the category, from the icon sheet.
    var iconAssetName: String {
        switch self {
        case .classic:        return "IconClassic"
        case .darkStories:    return "IconDark"
        case .funny:          return "IconFunny"
        case .logic:          return "IconLogic"
        case .mystery:        return "IconMystery"
        case .science:        return "IconScience"
        case .crime:          return "IconCrime"
        case .everyday:       return "IconEveryday"
        case .premiumStories: return "IconPremium"
        }
    }
}
