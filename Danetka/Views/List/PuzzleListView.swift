import SwiftUI

private enum PuzzleListDestination: Hashable {
    case detail(Puzzle)
    case hostSession(Puzzle)
}

struct PuzzleListView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(GameManager.self) private var gameManager
    @Environment(PaymentService.self) private var paymentService
    @Environment(UserService.self) private var userService
    @Environment(DailyStoryQuota.self) private var dailyQuota

    let category: PuzzleCategory

    /// Extra inset so classic cards don’t read edge-to-edge on narrow phones (matches Categories grid rhythm).
    private var classicListHorizontalInset: CGFloat {
        AppLayout.horizontalPadding(sizeClass: horizontalSizeClass) + 6
    }

    @State private var difficultyFilter: Difficulty? = nil
    @State private var unsolvedOnly = false
    @State private var destination: PuzzleListDestination?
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
            if category == .classic {
                classicStoriesScroll
            } else {
                defaultList
            }
        }
        .background(Color.black)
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
        .navigationDestination(item: $destination) { dest in
            switch dest {
            case .detail(let puzzle):
                PuzzleDetailView(puzzle: puzzle)
            case .hostSession(let puzzle):
                GameSessionView(puzzle: puzzle)
            }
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

    /// Tells free players how many stories they can still open today, instead of surprising them with the paywall.
    private var freeOpensPill: some View {
        let left = dailyQuota.opensLeftToday
        return HStack(spacing: 10) {
            Image(systemName: left > 0 ? "ticket.fill" : "hourglass")
                .foregroundStyle(left > 0 ? Color.red : Color.yellow)
            Text(left > 0
                 ? "\(left) of \(DailyStoryQuota.dailyLimit) free stories left today"
                 : "Free stories are used up for today")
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

    private var classicStoriesScroll: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(Array(puzzles.enumerated()), id: \.element.id) { index, puzzle in
                    let unlocked = isPuzzleUnlocked(puzzle)
                    ClassicStoryCard(
                        puzzle: puzzle,
                        artAssetName: ClassicStoryArt.assetName(for: puzzle) ?? puzzle.category.categoryArtAssetName,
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
                                openHost(puzzle)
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
                            openHost(puzzle)
                        } else {
                            showPaywall = true
                            Haptics.lightImpact()
                        }
                    } label: {
                        Image(systemName: unlocked ? "person.wave.2.fill" : "lock.fill")
                            .font(.body)
                            .foregroundStyle(unlocked ? Color.red : Color(red: 1.0, green: 0.85, blue: 0.35))
                            .frame(width: 44, height: 44)
                            .background(
                                Circle()
                                    .fill(Color.white.opacity(unlocked ? 0.08 : 0.12))
                            )
                            .accessibilityLabel(unlocked ? "Host session" : "Locked — unlock with Premium")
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
        guard dailyQuota.allowsOpening(puzzleId: puzzle.id, isPremium: isPremium) else {
            showPaywall = true
            Haptics.lightImpact()
            return
        }
        dailyQuota.recordOpen(puzzleId: puzzle.id, isPremium: isPremium)
        withAnimation(AppMotion.spring) {
            destination = .detail(puzzle)
        }
    }

    private func openHost(_ puzzle: Puzzle) {
        guard dailyQuota.allowsOpening(puzzleId: puzzle.id, isPremium: isPremium) else {
            showPaywall = true
            Haptics.lightImpact()
            return
        }
        dailyQuota.recordOpen(puzzleId: puzzle.id, isPremium: isPremium)
        withAnimation(AppMotion.spring) {
            destination = .hostSession(puzzle)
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
            .environment(DailyStoryQuota())
    }
}
