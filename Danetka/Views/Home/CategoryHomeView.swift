import SwiftUI

/// Home: logo bar, story of the day (with the time until the next one), your progress,
/// then the categories as illustrated tiles with real progress and, once there is enough data,
/// how many games were played in each.
struct CategoryHomeView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(PaymentService.self)   private var paymentService
    @Environment(UserService.self)      private var userService
    @Environment(GameManager.self)      private var gameManager

    @State private var showPaymentPopup = false
    @State private var premiumNavActive = false
    @State private var storyOfTheDayToOpen: Puzzle?

    private var gridColumns: [GridItem] {
        let count = horizontalSizeClass == .compact ? 2 : 3
        return Array(repeating: GridItem(.flexible(), spacing: 14), count: count)
    }

    private var hPad: CGFloat {
        AppLayout.horizontalPadding(sizeClass: horizontalSizeClass)
    }

    private var isPremium: Bool {
        paymentService.isPremium || userService.isPremium
    }

    private var regularCategories: [PuzzleCategory] {
        PuzzleCategory.allCases.filter { !$0.isPremium }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let story = gameManager.storyOfTheDay {
                    StoryOfTheDayCard(story: story) {
                        Haptics.lightImpact()
                        storyOfTheDayToOpen = story
                    }
                    .danetkaAppear(index: 0)
                }

                HomeProgressStrip(isPremium: isPremium) {
                    showPaymentPopup = true
                }
                .danetkaAppear(index: 1)

                HStack(alignment: .firstTextBaseline) {
                    Text("Categories")
                        .font(.system(.title3, design: .serif).weight(.bold))
                        .foregroundStyle(.white)
                    Spacer()
                    if let total = gameManager.playStats.totalPlays {
                        Label("\(StoryPlayStats.short(total)) games played", systemImage: "person.3.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.white.opacity(0.65))
                    }
                }

                LazyVGrid(columns: gridColumns, spacing: 14) {
                    ForEach(Array(regularCategories.enumerated()), id: \.element.id) { index, category in
                        NavigationLink(value: category) {
                            CategoryTile(category: category, isPremiumUser: isPremium)
                        }
                        .buttonStyle(.plain)
                        .danetkaAppear(index: index + 2)
                    }
                }

                PremiumCategoryBanner(isUnlocked: isPremium) {
                    if isPremium {
                        premiumNavActive = true
                    } else {
                        showPaymentPopup = true
                    }
                    Haptics.lightImpact()
                }
                .danetkaAppear(index: regularCategories.count + 2)
            }
            .padding(.horizontal, hPad)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .background(ScreenBackground(assetName: "BgHome", scrim: 0.35))
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.black.opacity(0.85), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                HStack(spacing: 8) {
                    Image("DarkStoriesLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 30, height: 30)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .accessibilityHidden(true)
                    Text("Dark Stories")
                        .font(.system(.headline, design: .rounded).weight(.heavy))
                        .foregroundStyle(.white)
                }
            }
            ToolbarItemGroup(placement: .topBarTrailing) {
                if userService.dailyStreak > 0 {
                    HStack(spacing: 2) {
                        GameIcon(name: "IconStreak", size: 22)
                        Text("\(userService.dailyStreak)")
                            .font(.subheadline.weight(.bold).monospacedDigit())
                            .foregroundStyle(.white)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(userService.dailyStreak) day streak")
                }
                NavigationLink(destination: ProfileView()) {
                    GameIcon(name: "IconProfile", size: 30)
                }
                .accessibilityLabel("Profile")
            }
        }
        .task { await gameManager.playStats.refresh() }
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
}

// MARK: - Story of the day

/// Big card on top. The countdown to tomorrow's story gives a reason to come back (the time is real).
private struct StoryOfTheDayCard: View {
    @Environment(GameManager.self) private var gameManager
    let story: Puzzle
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            ZStack(alignment: .bottomLeading) {
                Image(StoryArt.assetName(for: story))
                    .resizable()
                    .scaledToFill()
                    .frame(height: 210)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .accessibilityHidden(true)
                LinearGradient(colors: [.clear, .black.opacity(0.9)], startPoint: .center, endPoint: .bottom)

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text("Story of the day")
                            .font(.caption.weight(.heavy))
                            .textCase(.uppercase)
                            .foregroundStyle(GameColors.gold)
                        Spacer(minLength: 0)
                        TimelineView(.periodic(from: .now, by: 60)) { context in
                            Label("New in \(timeUntilTomorrow(from: context.date))", systemImage: "clock")
                                .font(.caption2.weight(.bold).monospacedDigit())
                                .foregroundStyle(Color.white.opacity(0.85))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(Color.black.opacity(0.55)))
                        }
                    }
                    Text(story.title)
                        .font(.system(.title2, design: .serif).weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.leading)
                    HStack(spacing: 8) {
                        DifficultyBadge(difficulty: story.difficulty)
                        if let stars = gameManager.bestStars(story) {
                            StarRow(filled: stars, size: 11)
                        }
                        Spacer(minLength: 0)
                        HStack(spacing: 4) {
                            Image(systemName: "play.fill")
                            Text(gameManager.isSolved(story) ? "Play again" : "Play")
                        }
                        .font(.subheadline.weight(.heavy))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(GameColors.no))
                    }
                }
                .padding(14)
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(GameColors.gold.opacity(0.45), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.5), radius: 14, y: 8)
        }
        .danetkaPressScale()
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens today’s story")
    }

    private func timeUntilTomorrow(from now: Date) -> String {
        let cal = Calendar.current
        guard let tomorrow = cal.nextDate(after: now, matching: DateComponents(hour: 0, minute: 0), matchingPolicy: .nextTime) else {
            return "--"
        }
        let minutes = max(0, Int(tomorrow.timeIntervalSince(now) / 60))
        return String(format: "%dh %02dm", minutes / 60, minutes % 60)
    }
}

// MARK: - Progress strip

/// Progress ring plus either free stories left (free players) or open cases (Premium).
private struct HomeProgressStrip: View {
    @Environment(GameManager.self) private var gameManager
    let isPremium: Bool
    let onUnlock: () -> Void

    private var solved: Int { gameManager.totalSolvedCount }
    private var total: Int { gameManager.totalPuzzleCount }

    var body: some View {
        HStack(spacing: 14) {
            progressRing
            VStack(alignment: .leading, spacing: 3) {
                Text(solved == 0 ? "Your case file is empty" : "\(solved) of \(total) cases closed")
                    .font(.headline)
                    .foregroundStyle(.white)
                if isPremium {
                    Text("\(max(total - solved, 0)) mysteries are still open.")
                        .font(.subheadline)
                        .foregroundStyle(Color.white.opacity(0.65))
                } else {
                    let left = gameManager.freeStoriesLeft(isPremiumUser: false)
                    Text(left > 0
                         ? "\(left) free stories left: \(AppConfig.freeStoriesPerCategory) in every category."
                         : "You've played every free story.")
                        .font(.subheadline)
                        .foregroundStyle(Color.white.opacity(0.65))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
            if !isPremium {
                Button(action: onUnlock) {
                    GameIcon(name: "IconCrown", size: 34)
                        .padding(6)
                        .background(Circle().fill(GameColors.gold.opacity(0.15)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Unlock all stories")
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.black.opacity(0.55))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.white.opacity(0.1), lineWidth: 1))
        )
    }

    private var progressRing: some View {
        let fraction = total > 0 ? Double(solved) / Double(total) : 0
        return ZStack {
            Circle()
                .stroke(Color.white.opacity(0.12), lineWidth: 6)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(GameColors.yes, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(AppMotion.spring, value: fraction)
            Text("\(Int((fraction * 100).rounded()))%")
                .font(.caption.weight(.bold).monospacedDigit())
                .foregroundStyle(.white)
        }
        .frame(width: 54, height: 54)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(solved) of \(total) stories solved")
    }
}

// MARK: - Category tile

private struct CategoryTile: View {
    @Environment(GameManager.self) private var gameManager
    let category: PuzzleCategory
    let isPremiumUser: Bool

    private var total: Int { gameManager.puzzleCount(in: category) }
    private var solved: Int { gameManager.solvedCount(in: category) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                Image(category.categoryArtAssetName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 104)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .accessibilityHidden(true)
                if !isPremiumUser {
                    Text("\(AppConfig.freeStoriesPerCategory) free")
                        .font(.caption2.weight(.heavy))
                        .textCase(.uppercase)
                        .foregroundStyle(.black)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(GameColors.yes))
                        .padding(8)
                }
            }
            .overlay(alignment: .bottomLeading) {
                GameIcon(name: category.iconAssetName, size: 40)
                    .offset(x: 8, y: 18)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(category.rawValue)
                    .font(.system(.subheadline, design: .serif).weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.leading, 44)
                HStack(spacing: 6) {
                    Text("\(solved)/\(total)")
                        .font(.caption2.weight(.bold).monospacedDigit())
                        .foregroundStyle(Color.white.opacity(0.75))
                    CategoryProgressBar(solved: solved, total: total, tint: GameColors.no)
                }
                if let plays = gameManager.playStats.plays(in: category) {
                    Label("\(StoryPlayStats.short(plays)) played", systemImage: "person.3.fill")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(GameColors.gold.opacity(0.9))
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 8)
            .padding(.bottom, 10)
        }
        .background(Color.black.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.4), radius: 10, y: 6)
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(category.rawValue), \(solved) of \(total) solved")
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Premium banner

private struct PremiumCategoryBanner: View {
    @Environment(GameManager.self) private var gameManager
    let isUnlocked: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .leading) {
                Image(PuzzleCategory.premiumStories.categoryArtAssetName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 130)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .accessibilityHidden(true)
                LinearGradient(colors: [.black.opacity(0.85), .black.opacity(0.2)], startPoint: .leading, endPoint: .trailing)
                HStack(spacing: 12) {
                    GameIcon(name: isUnlocked ? "IconPremium" : "IconCrown", size: 52)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Premium Stories")
                            .font(.system(.title3, design: .serif).weight(.bold))
                            .foregroundStyle(.white)
                        Text(isUnlocked
                             ? "\(gameManager.solvedCount(in: .premiumStories)) of \(gameManager.puzzleCount(in: .premiumStories)) solved"
                             : "\(gameManager.puzzleCount(in: .premiumStories)) extra mysteries and every story unlocked")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GameColors.gold.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: isUnlocked ? "chevron.right" : "lock.fill")
                        .font(.headline)
                        .foregroundStyle(GameColors.gold)
                }
                .padding(16)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [GameColors.gold.opacity(0.8), GameColors.gold.opacity(0.3)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: GameColors.gold.opacity(0.3), radius: 14, y: 6)
        }
        .danetkaPressScale()
        .accessibilityLabel(isUnlocked ? "Premium Stories" : "Premium Stories, locked. Unlock with Premium")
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
                Capsule().fill(Color.white.opacity(0.12))
                Capsule()
                    .fill(solved == total && total > 0 ? GameColors.yes : tint)
                    .frame(width: total > 0 ? geo.size.width * CGFloat(solved) / CGFloat(total) : 0)
            }
        }
        .frame(height: 4)
        .animation(AppMotion.spring, value: solved)
        .accessibilityHidden(true)
    }
}

#Preview {
    NavigationStack {
        CategoryHomeView()
            .environment(GameManager())
            .environment(PaymentService())
            .environment(UserService())
            .environment(BackgroundMusicService())
    }
}
