import SwiftUI

/// Short illustrated onboarding: three swipeable pages, no quiz, no voice-over.
/// 1. What the game is, 2. how the host answers, 3. what's free. Skip is always there.
/// (The type keeps its old name so the project file doesn't change.)
struct OnboardingQuizView: View {
    var onComplete: () -> Void

    @State private var page = 0

    private struct Page {
        let illustration: String
        let title: String
        let body: String
    }

    private let pages: [Page] = [
        Page(illustration: "IllusHowTo1",
             title: "Strange stories. One hidden truth.",
             body: "The host reads a short mystery out loud. Everyone else has to work out what really happened."),
        Page(illustration: "IllusHowTo2",
             title: "Ask. The host says yes or no.",
             body: "Players ask any yes/no question. Only the host sees the answer, and can reply “Doesn’t matter” too."),
        Page(illustration: "IllusAllSet",
             title: "Crack it fast, earn 3 stars",
             body: "Fewer hints mean more stars. You get \(AppConfig.freeStoriesPerCategory) free stories in every category to start."),
    ]

    private var isLast: Bool { page == pages.count - 1 }

    var body: some View {
        ZStack {
            ScreenBackground(assetName: "BgOnboarding", scrim: 0.45)

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    if !isLast {
                        Button("Skip") { finish() }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.white.opacity(0.75))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                    }
                }
                .frame(height: 44)

                TabView(selection: $page) {
                    ForEach(pages.indices, id: \.self) { index in
                        pageView(pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                pageDots
                    .padding(.bottom, 18)

                Button {
                    Haptics.lightImpact()
                    if isLast {
                        finish()
                    } else {
                        withAnimation(AppMotion.spring) { page += 1 }
                    }
                } label: {
                    Text(isLast ? "Start playing" : "Next")
                        .font(.headline.weight(.heavy))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(isLast ? GameColors.yes : GameColors.no)
                        )
                }
                .danetkaPressScale()
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .animation(AppMotion.spring, value: page)
    }

    private func pageView(_ item: Page) -> some View {
        VStack(spacing: 22) {
            Spacer(minLength: 8)
            Image(item.illustration)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 320, maxHeight: 320)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.5), radius: 18, y: 10)
                .accessibilityHidden(true)
            VStack(spacing: 10) {
                Text(item.title)
                    .font(.system(.title2, design: .serif).weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text(item.body)
                    .font(.body)
                    .foregroundStyle(Color.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 28)
            Spacer(minLength: 8)
        }
        .accessibilityElement(children: .combine)
    }

    private var pageDots: some View {
        HStack(spacing: 8) {
            ForEach(pages.indices, id: \.self) { index in
                Capsule()
                    .fill(index == page ? Color.white : Color.white.opacity(0.3))
                    .frame(width: index == page ? 22 : 8, height: 8)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(page + 1) of \(pages.count)")
    }

    private func finish() {
        Haptics.lightImpact()
        onComplete()
    }
}

#Preview {
    OnboardingQuizView(onComplete: {})
}
