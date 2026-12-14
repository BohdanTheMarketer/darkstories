import SwiftUI

struct PuzzleListView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(GameManager.self) private var gameManager
    @Environment(PaymentService.self) private var paymentService
    @Environment(UserService.self) private var userService

    let category: PuzzleCategory

    /// Extra inset so classic cards don’t read edge-to-edge on narrow phones (matches Categories grid rhythm).
    private var classicListHorizontalInset: CGFloat {
        AppLayout.horizontalPadding(sizeClass: horizontalSizeClass) + 6
    }

    @State private var difficultyFilter: Difficulty? = nil
    @State private var unsolvedOnly = false
    @State private var destination: Puzzle?
    @State private var showPaywall = false

    private var puzzles: [Puzzle] {
        gameManager.filteredPuzzles(category: category, difficulty: difficultyFilter, unsolvedOnly: unsolvedOnly)
    }

    private var isPremium: Bool {
        paymentService.isPremium || userService.isPremium
    }

    private func isPuzzleUnlocked(_ puzzle: Puzzle) -> Bool {
        gameManager.isFreemiumUnlocked(puzzle: puzzle, category: category, isPremiumUser: isPremium)
    }

    var body: some View {
        Group {
            if StoryArt.usesCardLayout(category: category, puzzles: puzzles) {
                classicStoriesScroll
            } else {
                defaultList
            }
        }
        .background(ScreenBackground(assetName: "BgStoryList", scrim: 0.68))
        .navigationTitle(category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Difficulty", selection: $difficultyFilter) {
                        Text("Any").tag(Optional<Difficulty>.none)
                        ForEach(Difficulty.allCases, id: \.self) { d in
                            Text(d.rawValue).tag(Optional(d))
                        }
                    }
                    Toggle("Unsolved only", isOn: $unsolvedOnly)
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                }
                .accessibilityLabel("Filters")
            }
        }
        .toolbarBackground(Color.black.opacity(0.92), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task { await gameManager.playStats.refresh() }
        .navigationDestination(item: $destination) { puzzle in
            PuzzleDetailView(puzzle: puzzle)
        }
        .safeAreaInset(edge: .bottom) {
            if !isPremium {
                freeOpensPill
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaymentPopupView()
        }
        .onChange(of: difficultyFilter) { _, _ in Haptics.lightImpact() }
        .onChange(of: unsolvedOnly) { _, _ in Haptics.lightImpact() }
    }

    /// Tells free players the rule up front (2 free stories in every category) instead of surprising them with the paywall.
    private var freeOpensPill: some View {
        let free = category.isPremium ? 0 : AppConfig.freeStoriesPerCategory
        let total = gameManager.puzzleCount(in: category)
        return HStack(spacing: 10) {
            GameIcon(name: "IconUnlocked", size: 24)
            Text(free > 0
                 ? "\(free) of \(total) stories here are free"
                 : "Premium Stories are part of Premium")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.white.opacity(0.85))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 0)
            Button("Unlock all") {
                showPaywall = true
                Haptics.lightImpact()
            }
            .font(.footnote.weight(.bold))
            .buttonStyle(.borderedProminent)
            .tint(Color.red)
            .controlSize(.small)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
        .environment(\.colorScheme, .dark)
        .padding(.horizontal, 16)
        .padding(.bottom, 6)
    }

    /// Category cover with progress and, once there is enough real data, how many games were played here.
    private var categoryHeader: some View {
        let solved = gameManager.solvedCount(in: category)
        let total = gameManager.puzzleCount(in: category)
        return ZStack(alignment: .bottomLeading) {
            Image(category.categoryArtAssetName)
                .resizable()
                .scaledToFill()
                .frame(height: 150)
                .frame(maxWidth: .infinity)
                .clipped()
                .accessibilityHidden(true)
            LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .top, endPoint: .bottom)
            HStack(alignment: .bottom, spacing: 12) {
                GameIcon(name: category.iconAssetName, size: 48)
                VStack(alignment: .leading, spacing: 4) {
                    Text(category.rawValue)
                        .font(.system(.title2, design: .serif).weight(.bold))
                        .foregroundStyle(.white)
                    HStack(spacing: 10) {
                        Text("\(solved) of \(total) solved")
                        if let plays = gameManager.playStats.plays(in: category) {
                            Label("\(StoryPlayStats.short(plays)) games played", systemImage: "person.3.fill")
                        }
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.75))
                }
                Spacer(minLength: 0)
            }
            .padding(14)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.white.opacity(0.15), lineWidth: 0.5))
    }

    private var classicStoriesScroll: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                categoryHeader
                ForEach(Array(puzzles.enumerated()), id: \.element.id) { index, puzzle in
                    let unlocked = isPuzzleUnlocked(puzzle)
                    ClassicStoryCard(
                        puzzle: puzzle,
                        artAssetName: StoryArt.assetName(for: puzzle),
                        isLocked: !unlocked,
                        onOpenDetail: {
                            if unlocked {
                                openDetail(puzzle)
                            } else {
                                showPaywall = true
                                Haptics.lightImpact()
                            }
                        },
                        onHost: {
                            if unlocked {
                                openDetail(puzzle)
                            } else {
                                showPaywall = true
                                Haptics.lightImpact()
                            }
                        }
                    )
                    .danetkaAppear(index: index)
                }
            }
            .padding(.vertical, 14)
            .padding(.bottom, 12)
        }
        .contentMargins(.horizontal, classicListHorizontalInset, for: .scrollContent)
        .scrollIndicators(.hidden)
    }

    private var defaultList: some View {
        List {
            ForEach(Array(puzzles.enumerated()), id: \.element.id) { index, puzzle in
                let unlocked = isPuzzleUnlocked(puzzle)
                HStack(alignment: .center, spacing: 10) {
                    Button {
                        if unlocked {
                            openDetail(puzzle)
                        } else {
                            showPaywall = true
                            Haptics.lightImpact()
                        }
                    } label: {
                        PuzzleRow(puzzle: puzzle, isLocked: !unlocked)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    Button {
                        if unlocked {
                            openDetail(puzzle)
                        } else {
                            showPaywall = true
                            Haptics.lightImpact()
                        }
                    } label: {
                        Image(systemName: unlocked ? "play.fill" : "lock.fill")
                            .font(.body)
                            .foregroundStyle(unlocked ? Color.red : Color(red: 1.0, green: 0.85, blue: 0.35))
                            .frame(width: 44, height: 44)
                            .background(
                                Circle()
                                    .fill(Color.white.opacity(unlocked ? 0.08 : 0.12))
                            )
                            .accessibilityLabel(unlocked ? "Play" : "Locked — unlock with Premium")
                    }
                    .buttonStyle(.borderless)
                }
                .listRowBackground(Color.white.opacity(0.06))
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 12))
                .danetkaAppear(index: index)
            }
        }
        .scrollContentBackground(.hidden)
    }

    private func openDetail(_ puzzle: Puzzle) {
        Haptics.lightImpact()
        withAnimation(AppMotion.spring) {
            destination = puzzle
        }
    }
}

private struct PuzzleRow: View {
    @Environment(GameManager.self) private var gameManager
    let puzzle: Puzzle
    var isLocked: Bool = false

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                Text(puzzle.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(isLocked ? 0.45 : 1))
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                    .minimumScaleFactor(0.88)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(alignment: .center, spacing: 8) {
                    DifficultyBadge(difficulty: puzzle.difficulty)
                        .opacity(isLocked ? 0.5 : 1)
                    if !isLocked, gameManager.isViewed(puzzle) {
                        Label("Opened", systemImage: "eye.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.white.opacity(0.5))
                            .labelStyle(.iconOnly)
                            .accessibilityLabel("Opened before")
                    }
                    if !isLocked, gameManager.isSolved(puzzle) {
                        Label("Done", systemImage: "checkmark.seal.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.green)
                            .labelStyle(.iconOnly)
                            .accessibilityLabel("Completed")
                    }
                    Spacer(minLength: 0)
                }
            }
            if isLocked {
                Image(systemName: "lock.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color(red: 1.0, green: 0.85, blue: 0.35).opacity(0.95))
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 2)
        .contentShape(Rectangle())
    }
}

#Preview {
    NavigationStack {
        PuzzleListView(category: .classic)
            .environment(GameManager())
            .environment(PaymentService())
            .environment(UserService())
    }
}
