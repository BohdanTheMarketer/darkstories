import SwiftUI

/// Wide noir story tile: art strip, serif title, gold difficulty pill, host action (matches reference layout).
struct ClassicStoryCard: View {
    @Environment(GameManager.self) private var gameManager
    let puzzle: Puzzle
    let artAssetName: String?
    /// When true, card is dimmed with a lock affordance; actions still route to parent (paywall).
    var isLocked: Bool = false
    let onOpenDetail: () -> Void
    let onHost: () -> Void

    private let corner: CGFloat = 20
    private let cardHeight: CGFloat = 172
    private var fakePlayersCount: Int {
        fakeStoriesRangeValue(min: 10_000, max: 500_000)
    }
    private var fakeRating: Double {
        let raw = Double(fakeStoriesRangeValue(min: 42, max: 50)) / 10.0
        return min(5.0, max(4.2, raw))
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Button(action: onOpenDetail) {
                ZStack {
                    ZStack(alignment: .bottomLeading) {
                        storyBackground
                            .frame(height: cardHeight)
                            .frame(maxWidth: .infinity)
                            .clipped()
                            .blur(radius: isLocked ? 2.5 : 0)

                        LinearGradient(
                            colors: [
                                .black.opacity(0.94),
                                .black.opacity(0.72),
                                .black.opacity(0.35),
                                .black.opacity(0.08),
                                .clear,
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .allowsHitTesting(false)
                        .opacity(isLocked ? 0.92 : 1)

                        VStack(alignment: .leading, spacing: 0) {
                            Text(puzzle.title)
                                .font(.system(.title3, design: .serif).weight(.semibold))
                                .foregroundStyle(Color(red: 0.96, green: 0.93, blue: 0.84).opacity(isLocked ? 0.5 : 1))
                                .multilineTextAlignment(.leading)
                                .lineLimit(3)
                                .minimumScaleFactor(0.82)
                                .shadow(color: .black.opacity(0.65), radius: 5, y: 2)

                            Spacer(minLength: 14)

                            HStack(spacing: 8) {
                                statsPill(systemImage: "person.2.fill", value: "\(formattedPlayers(fakePlayersCount)) played")
                                statsPill(systemImage: "star.fill", value: String(format: "%.1f", fakeRating))
                                Spacer(minLength: 0)
                            }
                            .opacity(isLocked ? 0.45 : 1)

                            Spacer(minLength: 10)

                            HStack(alignment: .center, spacing: 10) {
                                difficultyCapsule
                                    .opacity(isLocked ? 0.55 : 1)
                                if !isLocked, gameManager.isViewed(puzzle) {
                                    Image(systemName: "eye.fill")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Color(red: 0.78, green: 0.71, blue: 0.48))
                                        .accessibilityLabel("Opened before")
                                }
                                if !isLocked, gameManager.isSolved(puzzle) {
                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Color.red.opacity(0.95))
                                        .accessibilityLabel("Completed")
                                }
                                Spacer(minLength: 0)
                            }
                        }
                        .padding(.horizontal, 22)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
                    .frame(height: cardHeight)

                    if isLocked {
                        lockedScrim
                    }
                }
                .frame(height: cardHeight)
                .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: isLocked
                                    ? [
                                        Color(red: 1.0, green: 0.85, blue: 0.35).opacity(0.55),
                                        Color(red: 0.75, green: 0.5, blue: 0.1).opacity(0.35),
                                    ]
                                    : [Color.white.opacity(0.22), Color.white.opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: isLocked ? 1 : 0.5
                        )
                )
                .shadow(color: .black.opacity(0.45), radius: 14, x: 0, y: 8)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isLocked ? "Locked story, tap to unlock Premium" : puzzle.title)

            Button(action: onHost) {
                Image(systemName: isLocked ? "lock.fill" : "person.wave.2.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(
                        isLocked
                            ? Color(red: 1.0, green: 0.85, blue: 0.38)
                            : Color(red: 0.78, green: 0.66, blue: 0.38)
                    )
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(Color.black.opacity(isLocked ? 0.72 : 0.58))
                            .overlay(
                                Circle()
                                    .strokeBorder(
                                        (isLocked
                                            ? Color(red: 1.0, green: 0.82, blue: 0.35)
                                            : Color(red: 0.62, green: 0.52, blue: 0.32)).opacity(0.95),
                                        lineWidth: 1
                                    )
                            )
                    )
            }
            .buttonStyle(.borderless)
            .padding(.top, 14)
            .padding(.leading, 14)
            .padding(.trailing, 18)
            .padding(.bottom, 14)
            .accessibilityLabel(isLocked ? "Locked — unlock with Premium" : "Host session")
        }
    }

    private var lockedScrim: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.black.opacity(0.35),
                    Color.black.opacity(0.62),
                    Color.black.opacity(0.78),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .allowsHitTesting(false)

            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .allowsHitTesting(false)

            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.85, blue: 0.25).opacity(0.35),
                                    Color.clear,
                                ],
                                center: .center,
                                startRadius: 4,
                                endRadius: 36
                            )
                        )
                        .frame(width: 64, height: 64)

                    Image(systemName: "lock.fill")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.92, blue: 0.55),
                                    Color(red: 0.85, green: 0.6, blue: 0.12),
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: .black.opacity(0.4), radius: 4, y: 2)
                }

                VStack(spacing: 4) {
                    Text("Premium")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.white)
                    Text("Tap to unlock")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.72))
                }
            }
            .padding(.horizontal, 20)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private var storyBackground: some View {
        if let artAssetName {
            Image(artAssetName)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
        } else {
            LinearGradient(
                colors: [
                    Color(white: 0.1),
                    Color(white: 0.06),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var difficultyCapsule: some View {
        let bg: Color
        let fg: Color
        switch puzzle.difficulty {
        case .easy:
            bg = Color(red: 0.74, green: 0.72, blue: 0.54)
            fg = Color.black.opacity(0.85)
        case .medium:
            bg = Color(red: 0.5, green: 0.44, blue: 0.26)
            fg = Color.white.opacity(0.94)
        case .hard:
            bg = Color(red: 0.38, green: 0.32, blue: 0.19)
            fg = Color.white.opacity(0.96)
        }
        return Text(puzzle.difficulty.rawValue)
            .font(.caption.weight(.bold))
            .foregroundStyle(fg)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(bg))
    }

    private func statsPill(systemImage: String, value: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.system(size: 11, weight: .bold))
            Text(value)
                .font(.system(size: 11, weight: .bold))
                .monospacedDigit()
                .lineLimit(1)
        }
        .foregroundStyle(Color.white.opacity(0.95))
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(Color.black.opacity(0.45))
                .overlay(
                    Capsule()
                        .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.8)
                )
        )
    }

    private func formattedPlayers(_ value: Int) -> String {
        if value >= 100_000 {
            return String(format: "%.0fK", Double(value) / 1_000.0)
        }
        return "\(value)"
    }

    private func fakeStoriesRangeValue(min: Int, max: Int) -> Int {
        let seed = stableSeed(from: puzzle.title)
        let span = max - min + 1
        return min + (seed % span)
    }

    private func stableSeed(from source: String) -> Int {
        source.unicodeScalars.reduce(0) { partial, scalar in
            ((partial * 31) + Int(scalar.value)) & 0x7fffffff
        }
    }
}

#Preview {
    ClassicStoryCard(
        puzzle: MockData.puzzles.first { $0.category == .classic }!,
        artAssetName: "ClassicStory01",
        onOpenDetail: {},
        onHost: {}
    )
    .padding()
    .background(Color.black)
    .environment(GameManager())
}
