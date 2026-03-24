import SwiftUI

/// Category (or classic-specific) art with a soft fade into the content below.
struct StoryHeroImageView: View {
    let puzzle: Puzzle
    var height: CGFloat = 220

    @State private var gradientRevealed = false

    private var assetName: String {
        if let classic = ClassicStoryArt.assetName(for: puzzle) {
            return classic
        }
        return puzzle.category.categoryArtAssetName
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Image(assetName)
                .resizable()
                .scaledToFill()
                .frame(minWidth: 0, maxWidth: .infinity)
                .frame(height: height)
                .clipped()

            LinearGradient(
                colors: [
                    Color.clear,
                    Color.black.opacity(0.35),
                    Color.black.opacity(0.82),
                    Color.black,
                ],
                startPoint: UnitPoint(x: 0.5, y: 0.35),
                endPoint: .bottom
            )
            .frame(minWidth: 0, maxWidth: .infinity)
            .frame(height: height)
            .opacity(gradientRevealed ? 1 : 0.2)
            .allowsHitTesting(false)
        }
        .frame(minWidth: 0, maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5)
        )
        .compositingGroup()
        .shadow(color: Color.black.opacity(0.35), radius: 12, x: 0, y: 8)
        .onAppear {
            withAnimation(.easeOut(duration: 0.85)) {
                gradientRevealed = true
            }
        }
        .accessibilityHidden(true)
    }
}
