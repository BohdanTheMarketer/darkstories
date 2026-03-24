import SwiftUI

struct CategoryHomeView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(PaymentService.self)   private var paymentService
    @Environment(UserService.self)      private var userService

    @State private var showPaymentPopup = false
    @State private var premiumNavActive = false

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
                HomeSocialProofHeader(horizontalPadding: hPad)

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

            HomePremiumActivityToastOverlay(trailingPadding: hPad)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Categories")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.black.opacity(0.92), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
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
        .sheet(isPresented: $showPaymentPopup) {
            PaymentPopupView()
        }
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

                            Text("All stories + 50 premium mysteries")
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
    private var fakeStats: CategoryFakeStats {
        CategoryFakeStats(seedSource: category.rawValue)
    }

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
                        statsPill(systemImage: "book.closed.fill", value: "\(fakeStats.stories) stories")
                        statsPill(systemImage: "person.2.fill", value: fakeStats.playersText)
                        statsPill(systemImage: "star.fill", value: fakeStats.ratingText)
                    }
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
        .accessibilityLabel("\(category.rawValue) category, puzzles")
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
    let category: PuzzleCategory

    private let cardRadius: CGFloat = 22

    private var heroHeight: CGFloat {
        AppLayout.categoryHeroHeight(sizeClass: horizontalSizeClass)
    }
    private var fakeStats: CategoryFakeStats {
        CategoryFakeStats(seedSource: category.rawValue + "_premium")
    }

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
                    Text("Harry Potter & Lord of the Rings")
                        .font(.system(size: 10))
                        .foregroundStyle(Color(red: 1.0, green: 0.85, blue: 0.3).opacity(0.75))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 6) {
                    statsPill(systemImage: "book.closed.fill", value: "\(fakeStats.stories) stories")
                    statsPill(systemImage: "person.2.fill", value: fakeStats.playersText)
                    statsPill(systemImage: "star.fill", value: fakeStats.ratingText)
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

private struct CategoryFakeStats {
    let stories: Int
    let players: Int
    let rating: Double

    init(seedSource: String) {
        let seed = CategoryFakeStats.stableSeed(from: seedSource)
        stories = CategoryFakeStats.value(seed: seed, min: 12, max: 180)
        players = CategoryFakeStats.value(seed: seed / 3 + 17, min: 10_000, max: 500_000)
        let raw = Double(CategoryFakeStats.value(seed: seed / 5 + 29, min: 42, max: 50)) / 10.0
        rating = min(5.0, max(4.2, raw))
    }

    var playersText: String {
        if players >= 100_000 {
            return String(format: "%.1fK players", Double(players) / 1_000.0)
        }
        return "\(players) players"
    }

    var ratingText: String {
        String(format: "%.1f", rating)
    }

    private static func value(seed: Int, min: Int, max: Int) -> Int {
        let span = max - min + 1
        return min + (abs(seed) % span)
    }

    private static func stableSeed(from source: String) -> Int {
        source.unicodeScalars.reduce(0) { partial, scalar in
            ((partial * 33) + Int(scalar.value)) & 0x7fffffff
        }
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
