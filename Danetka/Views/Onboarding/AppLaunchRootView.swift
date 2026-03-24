import SwiftUI

/// Every app launch: logo → sound prompt → voiced tutorial + quiz → main UI.
struct AppLaunchRootView: View {
    private enum Phase {
        case logoSplash
        case soundPrompt
        case onboarding
        case main
    }

    @State private var phase: Phase = .logoSplash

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
                    withAnimation(.easeInOut(duration: 0.35)) {
                        phase = .main
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: phase)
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
            try? await Task.sleep(for: .seconds(3))
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.35)) {
                    phase = .soundPrompt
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
