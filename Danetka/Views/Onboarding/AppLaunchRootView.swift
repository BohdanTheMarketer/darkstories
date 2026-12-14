import SwiftUI

/// First launch: logo → sound prompt → voiced tutorial + quiz → main UI.
/// Later launches: a short logo splash → main UI. The tutorial can be replayed from Profile.
struct AppLaunchRootView: View {
    /// Set once the tutorial has been finished. Profile can reset it to replay the tutorial.
    static let onboardingDoneKey = "hasCompletedOnboarding"
    private enum Phase {
        case logoSplash
        case soundPrompt
        case onboarding
        case main
    }

    @State private var phase: Phase = .logoSplash
    @AppStorage(AppLaunchRootView.onboardingDoneKey) private var hasCompletedOnboarding = false

    var body: some View {
        ZStack {
            switch phase {
            case .main:
                mainShell
                    .transition(.opacity)
            case .logoSplash:
                logoSplash
                    .transition(.opacity)
            case .soundPrompt:
                OnboardingSoundPromptView {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        phase = .onboarding
                    }
                }
                .transition(.opacity)
            case .onboarding:
                OnboardingQuizView {
                    hasCompletedOnboarding = true
                    withAnimation(.easeInOut(duration: 0.35)) {
                        phase = .main
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: phase)
        .onChange(of: hasCompletedOnboarding) { _, done in
            // Profile → "Replay the how-to-play tutorial" resets the flag.
            if !done, phase == .main {
                phase = .onboarding
            }
        }
    }

    private var logoSplash: some View {
        LogoSplashView()
            .task {
                // Returning players skip the tutorial and see the logo only briefly.
                try? await Task.sleep(for: .seconds(hasCompletedOnboarding ? 1.2 : 3))
                await MainActor.run {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        phase = hasCompletedOnboarding ? .main : .soundPrompt
                    }
                }
            }
    }

    private var mainShell: some View {
        NavigationStack {
            CategoryHomeView()
        }
    }
}

/// Loader: the game logo (the YES / NO girl) with a soft pop-in, the title and a small spinner.
private struct LogoSplashView: View {
    @State private var appeared = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            // Faint green / red glow behind the logo, echoing its YES / NO halves.
            HStack(spacing: 0) {
                Color(red: 0.08, green: 0.55, blue: 0.2)
                Color(red: 0.7, green: 0.08, blue: 0.08)
            }
            .opacity(0.18)
            .blur(radius: 90)
            .ignoresSafeArea()

            VStack(spacing: 22) {
                Image("DarkStoriesLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 56, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 56, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.6), radius: 24, y: 12)
                    .scaleEffect(appeared ? 1 : 0.86)
                    .opacity(appeared ? 1 : 0)
                    .accessibilityHidden(true)

                VStack(spacing: 6) {
                    Text("Dark Stories")
                        .font(.system(size: 34, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Yes / No Riddles")
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(.white.opacity(0.6))
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 8)

                ProgressView()
                    .tint(.white.opacity(0.7))
                    .padding(.top, 8)
                    .opacity(appeared ? 1 : 0)
            }
            .padding(.horizontal, 32)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Dark Stories, loading")
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.72)) {
                appeared = true
            }
        }
    }
}

#Preview("Launch flow") {
    AppLaunchRootView()
        .environment(GameManager())
        .environment(PaymentService())
        .environment(UserService())
        .environment(BackgroundMusicService())
        .environment(DailyStoryQuota())
}
