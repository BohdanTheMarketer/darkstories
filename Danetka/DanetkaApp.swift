import SwiftUI

@main
struct DanetkaApp: App {
    @State private var gameManager    = GameManager()
    @State private var authService    = AuthService()
    @State private var userService    = UserService()
    @State private var paymentService = PaymentService()
    @State private var backgroundMusic = BackgroundMusicService()
    @State private var dailyStoryQuota = DailyStoryQuota()

    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            AppLaunchRootView()
                .environment(gameManager)
                .environment(authService)
                .environment(userService)
                .environment(paymentService)
                .environment(backgroundMusic)
                .environment(dailyStoryQuota)
                .preferredColorScheme(.dark)
                .tint(Color.red)
                .onChange(of: scenePhase) { newPhase in
                    if newPhase == .active {
                        Task {
                            // Refresh premium entitlements on every foreground
                            await paymentService.checkExistingPurchase(userService: userService)
                            // Update streak if user is signed in
                            if authService.isAuthenticated {
                                await userService.updateStreak()
                            }
                        }
                    }
                }
                .onChange(of: authService.userId) { userId in
                    guard let userId else { return }
                    Task {
                        await userService.loadProfile(userId: userId)
                        await gameManager.syncProgress(userId: userId)
                        await paymentService.checkExistingPurchase(userService: userService)
                    }
                }
        }
    }
}
