import SwiftUI

struct CategoryHomeView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(PaymentService.self)   private var paymentService
    @Environment(UserService.self)      private var userService
    @Environment(GameManager.self)      private var gameManager
    @Environment(DailyStoryQuota.self)  private var dailyQuota

    @State private var showPaymentPopup = false
    @State private var premiumNavActive = false
    @State private var storyOfTheDayToOpen: Puzzle?

    private var gridColumns: [GridItem] {
        if horizontalSizeClass == .compact {
            return [GridItem(.flexible(), spacing: 14)]
        }
        return [
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16),
        ]
    }

    private var hPad: CGFloat {
        AppLayout.horizontalPadding(sizeClass: horizontalSizeClass)
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                // Real progress instead of the old simulated "online now" counter and activity toasts,
                // which App Review can treat as misleading (guideline 2.3.1 / 5.6).
                HomeProgressHeader(horizontalPadding: hPad) { puzzle in
                    openStoryOfTheDay(puzzle)
                }

                LazyVGrid(columns: gridColumns, spacing: horizontalSizeClass == .compact ? 14 : 18) {
                    ForEach(Array(PuzzleCategory.allCases.enumerated()), id: \.element.id) { index, category in
                        Group {
                            if category.isPremium {
                                premiumTile(category: category)
                            } else {
                                NavigationLink(value: category) {
                                    CategoryTile(category: category)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .danetkaAppear(index: index)
                    }
                }
                .padding(.horizontal, hPad)
                .padding(.bottom, 28)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Categories")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.black.opacity(0.92), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    Image("DarkStoriesLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 28, height: 28)
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        .accessibilityHidden(true)
                    Text("Dark Stories")
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink(destination: ProfileView()) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.white.opacity(0.75))
                }
            }
        }
        .navigationDestination(for: PuzzleCategory.self) { category in
            PuzzleListView(category: category)
        }
        .navigationDestination(isPresented: $premiumNavActive) {
            PuzzleListView(category: .premiumStories)
        }
        .navigationDestination(item: $storyOfTheDayToOpen) { puzzle in
            PuzzleDetailView(puzzle: puzzle)
        }
        .sheet(isPresented: $showPaymentPopup) {
            PaymentPopupView()
        }
    }

    private func openStoryOfTheDay(_ puzzle: Puzzle) {
        let premium = paymentService.isPremium || userService.isPremium
        guard dailyQuota.allowsOpening(puzzleId: puzzle.id, isPremium: premium) else {
            showPaymentPopup = true
            Haptics.lightImpact()
            return
        }
        dailyQuota.recordOpen(puzzleId: puzzle.id, isPremium: premium)
        Haptics.lightImpact()
        storyOfTheDayToOpen = puzzle
    }

    // MARK: - Premium Tile

    @ViewBuilder
    private func premiumTile(category: PuzzleCategory) -> some View {
        let unlocked = paymentService.isPremium || userService.isPremium
        Button {
            if unlocked {
                premiumNavActive = true
            } else {
                showPaymentPopup = true
            }
        } label: {
            ZStack {
                // Base tile
                PremiumCategoryTile(category: category)

                if !unlocked {
                    // Blur scrim
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.ultraThinMaterial)

                    // Dark overlay
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.black.opacity(0.45))

                    // Lock badge
                    VStack(spacing: 10) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(Color(red: 1.0, green: 0.85, blue: 0.35))

                        VStack(spacing: 4) {
                            Text("Premium Stories")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(Color.white)

                            Text("Unlock every story, plus \(gameManager.puzzleCount(in: .premiumStories)) premium mysteries")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.white.opacity(0.65))
                                .multilineTextAlignment(.center)
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
        // Gold shimmer border for premium tile
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color(red: 1.0, green: 0.85, blue: 0.3).opacity(0.75),
                            Color(red: 0.8, green: 0.5, blue: 0.1).opacity(0.4),
                            Color(red: 1.0, green: 0.85, blue: 0.3).opacity(0.6),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: Color(red: 0.9, green: 0.7, blue: 0.1).opacity(0.35),
                radius: horizontalSizeClass == .compact ? 12 : 18, x: 0, y: 6)
    }
}

// MARK: - Regular Category Tile

private struct CategoryTile: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(GameManager.self) private var gameManager
    let category: PuzzleCategory

    private let cardRadius: CGFloat = 22

    private var heroHeight: CGFloat {
        AppLayout.categoryHeroHeight(sizeClass: horizontalSizeClass)
    }

    private var footerHPadding: CGFloat {
        horizontalSizeClass == .compact ? 11 : 14
    }

    private var footerVPadding: CGFloat {
        horizontalSizeClass == .compact ? 11 : 13
    }

    private var total: Int { gameManager.puzzleCount(in: category) }
    private var solved: Int { gameManager.solvedCount(in: category) }

    var body: some View {
        VStack(spacing: 0) {
            Image(category.categoryArtAssetName)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: heroHeight)
                .clipped()
                .accessibilityHidden(true)

            Rectangle()
                .fill(Color.white.opacity(0.12))
                .frame(maxWidth: .infinity)
                .frame(height: 1)

            HStack(alignment: .center, spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.09))
                    Circle()
                        .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.5)
                    Image(systemName: category.symbolName)
                        .font(.system(size: horizontalSizeClass == .compact ? 17 : 19, weight: .semibold))
                        .foregroundStyle(Color.red)
                        .symbolRenderingMode(.monochrome)
                }
                .frame(width: 36, height: 36)
                .fixedSize()

                VStack(alignment: .leading, spacing: 6) {
                    Text(category.rawValue)
                        .font(.system(.subheadline, design: .default, weight: .semibold))
                        .foregroundStyle(Color.white)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 6) {
                        statsPill(systemImage: "book.closed.fill", value: "\(total) stories")
                        statsPill(systemImage: "checkmark.seal.fill", value: "\(solved) solved")
                    }

                    CategoryProgressBar(solved: solved, total: total, tint: .red)
                }
            }
            .padding(.horizontal, footerHPadding)
            .padding(.vertical, footerVPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.05))
        }
        .clipShape(RoundedRectangle(cornerRadius: cardRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cardRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.22),
                            Color.white.opacity(0.06),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.5
                )
        )
        .shadow(color: Color.black.opacity(0.4), radius: horizontalSizeClass == .compact ? 10 : 16, x: 0, y: 8)
        .contentShape(RoundedRectangle(cornerRadius: cardRadius, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(category.rawValue), \(total) stories, \(solved) solved")
        .accessibilityAddTraits(.isButton)
    }

    private func statsPill(systemImage: String, value: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.system(size: 9, weight: .semibold))
            Text(value)
                .font(.system(size: 9, weight: .semibold))
                .lineLimit(1)
        }
        .foregroundStyle(Color.white.opacity(0.88))
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(
            Capsule()
                .fill(Color.black.opacity(0.25))
                .overlay(
                    Capsule()
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5)
                )
        )
    }
}

// MARK: - Premium Category Tile (base appearance)

private struct PremiumCategoryTile: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(GameManager.self) private var gameManager
    let category: PuzzleCategory

    private let cardRadius: CGFloat = 22

    private var heroHeight: CGFloat {
        AppLayout.categoryHeroHeight(sizeClass: horizontalSizeClass)
    }
    private var total: Int { gameManager.puzzleCount(in: category) }
    private var solved: Int { gameManager.solvedCount(in: category) }

    var body: some View {
        VStack(spacing: 0) {
            // Fantasy gradient background when no image is set
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.08, green: 0.04, blue: 0.18),
                        Color(red: 0.18, green: 0.06, blue: 0.08),
                        Color(red: 0.08, green: 0.04, blue: 0.18),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Image(category.categoryArtAssetName)
                    .resizable()
                    .scaledToFill()

                // Subtle magical particles overlay
                StarfieldView()
            }
            .frame(maxWidth: .infinity)
            .frame(height: heroHeight)
            .clipped()
            .accessibilityHidden(true)

            Rectangle()
                .fill(Color(red: 1.0, green: 0.85, blue: 0.3).opacity(0.25))
                .frame(maxWidth: .infinity)
                .frame(height: 1)

            HStack(alignment: .center, spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.85, blue: 0.3).opacity(0.12))
                    Circle()
                        .strokeBorder(Color(red: 1.0, green: 0.85, blue: 0.3).opacity(0.3), lineWidth: 0.5)
                    Image(systemName: category.symbolName)
                        .font(.system(size: horizontalSizeClass == .compact ? 17 : 19, weight: .semibold))
                        .foregroundStyle(Color(red: 1.0, green: 0.85, blue: 0.3))
                        .symbolRenderingMode(.monochrome)
                }
                .frame(width: 36, height: 36)
                .fixedSize()

                VStack(alignment: .leading, spacing: 1) {
                    Text(category.rawValue)
                        .font(.system(.subheadline, design: .default, weight: .semibold))
                        .foregroundStyle(Color.white)
                        .lineLimit(1)
                    Text("Real cases and true stories")
                        .font(.system(size: 10))
                        .foregroundStyle(Color(red: 1.0, green: 0.85, blue: 0.3).opacity(0.75))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 6) {
                    statsPill(systemImage: "book.closed.fill", value: "\(total) stories")
                    statsPill(systemImage: "checkmark.seal.fill", value: "\(solved) solved")
                }
            }
            .padding(.horizontal, horizontalSizeClass == .compact ? 11 : 14)
            .padding(.vertical, horizontalSizeClass == .compact ? 11 : 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.12, green: 0.06, blue: 0.22).opacity(0.95),
                        Color(red: 0.08, green: 0.04, blue: 0.16).opacity(0.95),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: cardRadius, style: .continuous))
        .shadow(color: Color.black.opacity(0.5), radius: horizontalSizeClass == .compact ? 10 : 16, x: 0, y: 8)
    }

    private func statsPill(systemImage: String, value: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.system(size: 9, weight: .semibold))
            Text(value)
                .font(.system(size: 9, weight: .semibold))
                .lineLimit(1)
        }
        .foregroundStyle(Color.white.opacity(0.9))
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(
            Capsule()
                .fill(Color.black.opacity(0.28))
                .overlay(
                    Capsule()
                        .strokeBorder(Color(red: 1.0, green: 0.85, blue: 0.3).opacity(0.25), lineWidth: 0.5)
                )
        )
    }
}

// MARK: - Progress visuals

/// Thin solved/total bar on each category tile.
private struct CategoryProgressBar: View {
    let solved: Int
    let total: Int
    let tint: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.1))
                Capsule()
                    .fill(solved == total && total > 0 ? Color.green : tint)
                    .frame(width: total > 0 ? geo.size.width * CGFloat(solved) / CGFloat(total) : 0)
            }
        }
        .frame(height: 4)
        .animation(AppMotion.spring, value: solved)
        .accessibilityHidden(true)
    }
}

/// Top of the home screen: story of the day, overall progress ring and the player's streak.
private struct HomeProgressHeader: View {
    @Environment(GameManager.self) private var gameManager
    @Environment(UserService.self) private var userService
    let horizontalPadding: CGFloat
    let onOpenStory: (Puzzle) -> Void

    private var solved: Int { gameManager.totalSolvedCount }
    private var total: Int { gameManager.totalPuzzleCount }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                progressRing
                VStack(alignment: .leading, spacing: 4) {
                    Text(solved == 0 ? "Your case file is empty" : "\(solved) of \(total) stories solved")
                        .font(.headline)
                        .foregroundStyle(Color.white)
                    Text(solved == 0
                         ? "Gather your friends and crack your first story."
                         : "Keep going. \(max(total - solved, 0)) mysteries are still open.")
                        .font(.subheadline)
                        .foregroundStyle(Color.white.opacity(0.6))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                if userService.dailyStreak > 0 {
                    VStack(spacing: 2) {
                        Image(systemName: "flame.fill")
                            .foregroundStyle(Color.orange)
                        Text("\(userService.dailyStreak)")
                            .font(.headline.monospacedDigit())
                            .foregroundStyle(Color.white)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(userService.dailyStreak) day streak")
                }
            }

            if let story = gameManager.storyOfTheDay {
                Button {
                    onOpenStory(story)
                } label: {
                    storyOfTheDayCard(story)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.top, 12)
        .padding(.bottom, 18)
    }

    private var progressRing: some View {
        let fraction = total > 0 ? Double(solved) / Double(total) : 0
        return ZStack {
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: 6)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Color.red, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(AppMotion.spring, value: fraction)
            Text("\(Int((fraction * 100).rounded()))%")
                .font(.caption.weight(.bold).monospacedDigit())
                .foregroundStyle(Color.white)
        }
        .frame(width: 56, height: 56)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(solved) of \(total) stories solved")
    }

    private func storyOfTheDayCard(_ story: Puzzle) -> some View {
        ZStack(alignment: .bottomLeading) {
            Image(StoryArt.assetName(for: story))
                .resizable()
                .scaledToFill()
                .frame(height: 120)
                .frame(maxWidth: .infinity)
                .clipped()
                .accessibilityHidden(true)
            LinearGradient(
                colors: [Color.black.opacity(0.0), Color.black.opacity(0.85)],
                startPoint: .top,
                endPoint: .bottom
            )
            VStack(alignment: .leading, spacing: 4) {
                Label("Story of the day", systemImage: "sparkles")
                    .font(.caption.weight(.bold))
                    .textCase(.uppercase)
                    .foregroundStyle(Color.red)
                Text(story.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                HStack(spacing: 8) {
                    DifficultyBadge(difficulty: story.difficulty)
                    Text(story.category.rawValue)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.white.opacity(0.7))
                    if gameManager.isSolved(story) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(Color.green)
                            .accessibilityLabel("Solved")
                    }
                }
            }
            .padding(14)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.red.opacity(0.35), lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens today’s story")
    }
}

// MARK: - Starfield decorative overlay

private struct StarfieldView: View {
    private let stars: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: CGFloat)] = {
        var result: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: CGFloat)] = []
        for i in 0..<30 {
            let seed = Double(i)
            result.append((
                x: CGFloat(((seed * 73.1).truncatingRemainder(dividingBy: 100)) / 100),
                y: CGFloat(((seed * 47.3).truncatingRemainder(dividingBy: 100)) / 100),
                size: CGFloat(((seed * 31.7).truncatingRemainder(dividingBy: 3)) + 1),
                opacity: CGFloat(((seed * 19.2).truncatingRemainder(dividingBy: 60)) / 100 + 0.2)
            ))
        }
        return result
    }()

    var body: some View {
        GeometryReader { geo in
            ForEach(0..<stars.count, id: \.self) { i in
                let star = stars[i]
                Circle()
                    .fill(Color.white)
                    .frame(width: star.size, height: star.size)
                    .position(
                        x: star.x * geo.size.width,
                        y: star.y * geo.size.height
                    )
                    .opacity(star.opacity)
            }
        }
    }
}

#Preview {
    NavigationStack {
        CategoryHomeView()
            .environment(GameManager())
            .environment(PaymentService())
            .environment(UserService())
            .environment(BackgroundMusicService())
            .environment(DailyStoryQuota())
    }
}
