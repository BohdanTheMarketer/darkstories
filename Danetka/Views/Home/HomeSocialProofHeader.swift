import SwiftUI

/// NOT USED since the home screen switched to real progress (HomeProgressHeader in CategoryHomeView).
/// The numbers and activity shown here are simulated, which App Review can reject as misleading,
/// so keep it unused unless it is wired to real data.
/// Live-style social proof strip for the category home: online count, ticker, and premium toasts.
struct HomeSocialProofHeader: View {
    let horizontalPadding: CGFloat

    @State private var onlineCount = Int.random(in: 3_000...10_000)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            onlineRow
            RunningTickerView(line: HomeSocialProofCopy.marqueeLine)
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.top, 8)
        .padding(.bottom, 16)
        .onReceive(Timer.publish(every: 10, on: .main, in: .common).autoconnect()) { _ in
            tickOnlineCount()
        }
    }

    private var onlineRow: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(Color.green.opacity(0.85))
                .frame(width: 8, height: 8)
                .overlay(
                    Circle()
                        .stroke(Color.green.opacity(0.35), lineWidth: 3)
                        .scaleEffect(1.6)
                )
            Text("\(formatInt(onlineCount)) online now")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.white)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5)
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("About \(onlineCount) players online now, illustrative activity")
    }

    private func tickOnlineCount() {
        let factor = Double.random(in: 0.98...1.02)
        let next = Int((Double(onlineCount) * factor).rounded())
        onlineCount = min(10_000, max(3_000, next))
    }

    private func formatInt(_ n: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = ","
        return f.string(from: NSNumber(value: n)) ?? "\(n)"
    }
}

// MARK: - Copy & data

private enum HomeSocialProofCopy {
    /// Real Premium Stories titles from the catalog (the old list named third-party franchises).
    static let premiumStoryTitles: [String] = {
        let titles = PuzzleCatalog.all.filter { $0.category == .premiumStories }.map(\.title)
        return titles.isEmpty ? ["Premium Stories"] : titles
    }()

    static let marqueeLine: String = {
        let chunks = [
            "Mystery host in Lisbon just revealed a solution to a full table",
            "Party “Friday Dark Stories” in Chicago unlocked 4 stories in one night",
            "2,400+ new riddles read aloud worldwide in the last 24h",
            "Tokyo crew solved Funny → Logic back-to-back in 18 minutes",
            "Berlin: first-timer guessed the twist on hint #1",
            "Solo player in Sydney streaked 6 classics before midnight",
            "Hosts in 37 countries ran a story in the last hour",
            "Average table size tonight: 5.2 players — bring one more chair",
            "Premium pack: most-shared story this week — “The Boy Who Lived”",
            "Crime category spike: +18% solves vs yesterday",
            "Mystery night in Prague: zero hints used on story #3",
            "Daily challenge: 412 teams cleared a Hard riddle before dessert",
        ]
        return chunks.joined(separator: "   •   ")
    }()

    static func randomPremiumStoryTitle() -> String {
        premiumStoryTitles.randomElement() ?? premiumStoryTitles[0]
    }

    static func randomMaskedPlayer() -> String {
        let masks = ["***", "J***n", "M***a", "K***e", "S***h", "R***y", "L***o", "T***s"]
        return masks.randomElement() ?? "***"
    }
}

// MARK: - Premium toast (screen corner)

/// Top-trailing toast every 2 minutes: masked user + premium story title.
struct HomePremiumActivityToastOverlay: View {
    let trailingPadding: CGFloat

    @State private var visible = false
    @State private var userMask = "***"
    @State private var storyTitle = ""
    @State private var loopTask: Task<Void, Never>?

    var body: some View {
        Group {
            if visible {
                premiumBubble
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
        }
        .padding(.trailing, trailingPadding)
        .padding(.top, 6)
        .allowsHitTesting(false)
        .onAppear { startLoop() }
        .onDisappear {
            loopTask?.cancel()
            loopTask = nil
        }
    }

    private var premiumBubble: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "wand.and.stars")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(red: 1.0, green: 0.85, blue: 0.35))
                Text("Premium solved")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color.white.opacity(0.9))
            }
            Text("User \(userMask) just cracked “\(storyTitle)”")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.82))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: 268, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(red: 0.12, green: 0.08, blue: 0.2).opacity(0.96))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.85, blue: 0.35).opacity(0.55),
                                    Color(red: 0.7, green: 0.45, blue: 0.15).opacity(0.25),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: Color.black.opacity(0.45), radius: 14, x: -4, y: 8)
    }

    private func startLoop() {
        loopTask?.cancel()
        loopTask = Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(120))
                guard !Task.isCancelled else { break }
                userMask = HomeSocialProofCopy.randomMaskedPlayer()
                storyTitle = HomeSocialProofCopy.randomPremiumStoryTitle()
                withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                    visible = true
                }
                try? await Task.sleep(for: .seconds(5))
                guard !Task.isCancelled else { break }
                withAnimation(.easeInOut(duration: 0.35)) {
                    visible = false
                }
            }
        }
    }
}

// MARK: - Marquee

private struct WidthPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private struct RunningTickerView: View {
    let line: String
    @State private var unitWidth: CGFloat = 0
    @State private var animate = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let gap: CGFloat = 48
                ZStack(alignment: .leading) {
                    HStack(spacing: gap) {
                        Text(line)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.white.opacity(0.78))
                            .fixedSize(horizontal: true, vertical: false)
                            .background(
                                GeometryReader { g in
                                    Color.clear.preference(key: WidthPreferenceKey.self, value: g.size.width)
                                }
                            )
                        Text(line)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.white.opacity(0.78))
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .offset(x: animate ? -(unitWidth + gap) : 0)
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .leading)
                    .onPreferenceChange(WidthPreferenceKey.self) { w in
                        guard w > 0, unitWidth == 0 else { return }
                        unitWidth = w
                        animate = true
                    }
                    .animation(.linear(duration: 126).repeatForever(autoreverses: false), value: animate)

                    TickerHighlightSweep()
                        .allowsHitTesting(false)
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .leading)
                .clipped()
            }
            .frame(height: 22)

            TickerMovingGoldLine()
        }
        .accessibilityHidden(true)
    }
}

/// Soft gold beam that sweeps across the scrolling text.
private struct TickerHighlightSweep: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: false)) { timeline in
            GeometryReader { geo in
                let w = max(geo.size.width, 1)
                let cycle: Double = 2.8
                let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: cycle) / cycle
                let beamWidth = min(w * 0.34, 140)
                let x = -beamWidth * 0.35 + CGFloat(t) * (w + beamWidth)

                LinearGradient(
                    colors: [
                        Color.clear,
                        Color(red: 1.0, green: 0.88, blue: 0.42).opacity(0.22),
                        Color(red: 1.0, green: 0.82, blue: 0.28).opacity(0.5),
                        Color(red: 1.0, green: 0.88, blue: 0.42).opacity(0.22),
                        Color.clear,
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: beamWidth, height: geo.size.height + 4)
                .blur(radius: 1.2)
                .position(x: x, y: geo.size.height / 2)
            }
        }
    }
}

/// Thin track with a bright gold segment that travels along it (draws the eye to the ticker).
private struct TickerMovingGoldLine: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: false)) { timeline in
            GeometryReader { geo in
                let w = max(geo.size.width, 1)
                let cycle: Double = 2.4
                let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: cycle) / cycle
                let segment = min(w * 0.22, 88)
                let x = -segment * 0.2 + CGFloat(t) * (w + segment * 0.6)

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 2)

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.78, blue: 0.22).opacity(0.25),
                                    Color(red: 1.0, green: 0.9, blue: 0.45),
                                    Color(red: 1.0, green: 0.78, blue: 0.22).opacity(0.25),
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: segment, height: 3)
                        .shadow(color: Color(red: 1.0, green: 0.75, blue: 0.15).opacity(0.55), radius: 5, y: 0)
                        .position(x: x, y: 1.5)
                }
            }
        }
        .frame(height: 3)
    }
}

#Preview {
    ScrollView {
        HomeSocialProofHeader(horizontalPadding: 16)
    }
    .background(Color.black)
}
