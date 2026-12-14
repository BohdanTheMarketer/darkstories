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
        ZStack {
            Color.black.ignoresSafeArea()
            Image("DarkStoriesLogo")
                .resizable()
                .scaledToFit()
                .padding(.horizontal, 36)
                .padding(.vertical, 24)
                .accessibilityLabel("Dark Stories")
        }
        .task {
            // Returning players skip the tutorial and see the logo only briefly.
            try? await Task.sleep(for: .seconds(hasCompletedOnboarding ? 1 : 3))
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

#Preview("Launch flow") {
    AppLaunchRootView()
        .environment(GameManager())
        .environment(PaymentService())
        .environment(UserService())
        .environment(BackgroundMusicService())
        .environment(DailyStoryQuota())
}
