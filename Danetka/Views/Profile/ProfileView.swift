import SwiftUI
import MessageUI

struct ProfileView: View {
    @Environment(AuthService.self)   private var authService
    @Environment(UserService.self)   private var userService
    @Environment(GameManager.self)   private var gameManager
    @Environment(BackgroundMusicService.self) private var backgroundMusic
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var showSignIn = false
    @State private var showMailComposer = false
    @State private var editingName = ""
    @State private var editingSurname = ""
    @State private var isEditingIdentity = false
    @State private var signOutError: String?
    @AppStorage(AppLaunchRootView.onboardingDoneKey) private var hasCompletedOnboarding = true

    private var hPad: CGFloat {
        AppLayout.horizontalPadding(sizeClass: horizontalSizeClass)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                musicSettingsCard
                if authService.isAuthenticated {
                    authenticatedContent
                } else {
                    unauthenticatedContent
                }
            }
            .padding(.horizontal, hPad)
            .padding(.top, 16)
            .padding(.bottom, 40)
        }
        .background(ScreenBackground(assetName: "BgProfile", scrim: 0.72))
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.black.opacity(0.92), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .sheet(isPresented: $showSignIn) {
            AuthView()
        }
        .sheet(isPresented: $showMailComposer) {
            MailComposer(
                recipient: AppConfig.supportEmail,
                subject: AppConfig.supportSubject,
                isPresented: $showMailComposer
            )
        }
        .task(id: authService.userId) {
            guard let uid = authService.userId else { return }
            await userService.loadProfile(userId: uid)
            await gameManager.syncProgress(userId: uid)
            await userService.updateStreak()
        }
    }

    // MARK: - Authenticated

    private var authenticatedContent: some View {
        VStack(spacing: 24) {
            avatarHeader
            identityCard
            progressCard
            streakCard
            billingCard
            supportCard
            signOutButton
        }
    }

    // MARK: - Avatar Header

    private var avatarHeader: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.08))
                Circle()
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                Text(avatarInitials)
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.85))
            }
            .frame(width: 80, height: 80)

            Text(userService.profile?.displayName ?? "")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color.white)

            if let email = userService.profile?.email ?? authService.currentUser?.email {
                Text(email)
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.5))
            }

            if userService.isPremium {
                HStack(spacing: 6) {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 11, weight: .semibold))
                    Text("Premium Member")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(Color(red: 0.9, green: 0.7, blue: 0.2))
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Color(red: 0.9, green: 0.7, blue: 0.2).opacity(0.12))
                .clipShape(Capsule())
            }
        }
        .padding(.vertical, 8)
    }

    private var avatarInitials: String {
        let name = userService.profile?.name?.first.map(String.init) ?? ""
        let surname = userService.profile?.surname?.first.map(String.init) ?? ""
        let combined = name + surname
        return combined.isEmpty ? "?" : combined.uppercased()
    }

    // MARK: - Identity Card

    private var identityCard: some View {
        ProfileCard(title: "Identity", icon: "person.fill") {
            if isEditingIdentity {
                VStack(spacing: 12) {
                    ProfileTextField(placeholder: "First name", text: $editingName)
                    ProfileTextField(placeholder: "Last name", text: $editingSurname)
                    HStack(spacing: 12) {
                        Button("Cancel") {
                            isEditingIdentity = false
                        }
                        .font(.system(size: 14))
                        .foregroundStyle(Color.white.opacity(0.5))

                        Spacer()

                        Button("Save") {
                            Task {
                                await userService.updateProfile(
                                    name: editingName.isEmpty ? nil : editingName,
                                    surname: editingSurname.isEmpty ? nil : editingSurname
                                )
                                isEditingIdentity = false
                            }
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.red)
                    }
                }
            } else {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        ProfileRow(label: "Name", value: userService.profile?.name ?? "—")
                        Divider().background(Color.white.opacity(0.08))
                        ProfileRow(label: "Surname", value: userService.profile?.surname ?? "—")
                        Divider().background(Color.white.opacity(0.08))
                        ProfileRow(label: "Email", value: userService.profile?.email ?? authService.currentUser?.email ?? "—")
                    }

                    Spacer()

                    Button {
                        editingName = userService.profile?.name ?? ""
                        editingSurname = userService.profile?.surname ?? ""
                        isEditingIdentity = true
                    } label: {
                        Image(systemName: "pencil.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(Color.white.opacity(0.35))
                    }
                    .alignmentGuide(.top) { $0[.top] }
                }
            }
        }
    }

    // MARK: - Music

    private var musicSettingsCard: some View {
        ProfileCard(title: "Music", icon: "waveform") {
            VStack(alignment: .leading, spacing: 14) {
                Toggle(isOn: Binding(
                    get: { backgroundMusic.isEnabled },
                    set: { backgroundMusic.setEnabled($0) }
                )) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Background music")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.white)
                        Text("Quiet playlist loops while you browse.")
                            .font(.caption)
                            .foregroundStyle(Color.white.opacity(0.45))
                    }
                }
                .tint(Color.red)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Volume")
                            .font(.caption)
                            .foregroundStyle(Color.white.opacity(0.45))
                        Spacer()
                        Text("\(Int(backgroundMusic.volume * 100))%")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color.white.opacity(0.55))
                            .monospacedDigit()
                    }
                    Slider(
                        value: Binding(
                            get: { Double(backgroundMusic.volume) },
                            set: { backgroundMusic.setVolume(Float($0)) }
                        ),
                        in: 0...1
                    )
                    .tint(Color.red)
                    .disabled(!backgroundMusic.isEnabled)
                }

                Divider().background(Color.white.opacity(0.12))

                Button {
                    Haptics.lightImpact()
                    hasCompletedOnboarding = false
                } label: {
                    Label("Replay the how-to-play tutorial", systemImage: "graduationcap.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                .accessibilityHint("Shows the tutorial again")
            }
        }
    }

    // MARK: - Progress Card

    private var progressCard: some View {
        ProfileCard(title: "Progress", icon: "chart.bar.fill") {
            VStack(spacing: 14) {
                HStack {
                    Text("Total Puzzles Solved")
                        .font(.subheadline)
                        .foregroundStyle(Color.white.opacity(0.65))
                    Spacer()
                    Text("\(gameManager.totalSolvedCount) / \(gameManager.totalPuzzleCount)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.white)
                }

                ProgressView(value: Double(gameManager.totalSolvedCount),
                             total: Double(max(gameManager.totalPuzzleCount, 1)))
                    .tint(Color.red)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Capsule())

                Divider().background(Color.white.opacity(0.08))

                ForEach(PuzzleCategory.allCases) { category in
                    let solved = gameManager.solvedCount(in: category)
                    let total = gameManager.puzzleCount(in: category)
                    if total > 0 {
                        HStack {
                            Image(systemName: category.symbolName)
                                .font(.system(size: 13))
                                .foregroundStyle(category.isPremium ? Color(red: 0.9, green: 0.7, blue: 0.2) : Color.red)
                                .frame(width: 18)
                            Text(category.rawValue)
                                .font(.caption)
                                .foregroundStyle(Color.white.opacity(0.6))
                            Spacer()
                            Text("\(solved)/\(total)")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(Color.white.opacity(0.8))
                        }
                    }
                }
            }
        }
    }

    // MARK: - Streak Card

    private var streakCard: some View {
        ProfileCard(title: "Daily Streak", icon: "flame.fill") {
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("\(userService.dailyStreak)")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            userService.dailyStreak > 0
                            ? Color(red: 1.0, green: 0.55, blue: 0.1)
                            : Color.white.opacity(0.3)
                        )
                    Text("day streak")
                        .font(.caption)
                        .foregroundStyle(Color.white.opacity(0.5))
                }

                Divider()
                    .frame(height: 50)
                    .background(Color.white.opacity(0.1))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Last active")
                        .font(.caption)
                        .foregroundStyle(Color.white.opacity(0.45))
                    if let date = userService.profile?.lastActiveDate {
                        Text(date, style: .date)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Color.white.opacity(0.8))
                    } else {
                        Text("Today")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Color.white.opacity(0.8))
                    }
                }

                Spacer()
            }
        }
    }

    // MARK: - Billing Card

    private var billingCard: some View {
        ProfileCard(title: "Billing", icon: "creditcard.fill") {
            if userService.isPremium {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(Color(red: 0.9, green: 0.7, blue: 0.2))
                        Text("Lifetime Premium Access")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.white)
                    }

                    if let date = userService.profile?.premiumPurchasedAt {
                        Text("Purchased \(date.formatted(date: .long, time: .omitted))")
                            .font(.caption)
                            .foregroundStyle(Color.white.opacity(0.5))
                    }

                    if let record = userService.billingRecords.first {
                        Divider().background(Color.white.opacity(0.08))
                        HStack {
                            Text("Transaction")
                                .font(.caption)
                                .foregroundStyle(Color.white.opacity(0.45))
                            Spacer()
                            Text(record.formattedAmount)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(Color.white.opacity(0.7))
                        }
                    }
                }
            } else {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Free Plan")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.white)
                        Text("Upgrade to access Premium Stories")
                            .font(.caption)
                            .foregroundStyle(Color.white.opacity(0.5))
                    }
                    Spacer()
                    Image(systemName: "lock.fill")
                        .foregroundStyle(Color.white.opacity(0.3))
                }
            }
        }
    }

    // MARK: - Support Card

    private var supportCard: some View {
        ProfileCard(title: "Support", icon: "envelope.fill") {
            VStack(alignment: .leading, spacing: 12) {
                Text("Have a question or found a bug? We're happy to help.")
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.6))
                    .lineSpacing(3)

                Button {
                    if MFMailComposeViewController.canSendMail() {
                        showMailComposer = true
                    } else {
                        // Fallback: open mailto URL
                        let subject = AppConfig.supportSubject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                        if let url = URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") {
                            UIApplication.shared.open(url)
                        }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "envelope.badge.fill")
                            .font(.system(size: 14))
                        Text("Email Support")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.5)
                    )
                }
            }
        }
    }

    // MARK: - Sign Out

    private var signOutButton: some View {
        VStack(spacing: 8) {
            if let error = signOutError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(Color.red.opacity(0.85))
            }
            Button {
                Task {
                    do {
                        try await authService.signOut()
                    } catch {
                        signOutError = error.localizedDescription
                    }
                }
            } label: {
                Text("Sign Out")
                    .font(.system(size: 15))
                    .foregroundStyle(Color.red.opacity(0.75))
            }
        }
        .padding(.top, 4)
    }

    // MARK: - Unauthenticated

    private var unauthenticatedContent: some View {
        VStack(spacing: 24) {
            Image(systemName: "person.circle")
                .font(.system(size: 72, weight: .thin))
                .foregroundStyle(Color.white.opacity(0.3))
                .padding(.top, 40)

            VStack(spacing: 8) {
                Text("Sign in to sync your progress")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.white)
                    .multilineTextAlignment(.center)

                Text("Track your daily streak and keep your solved stories and Premium on all your devices.")
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.55))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 8)
            }

            Button {
                showSignIn = true
            } label: {
                Text("Sign In / Create Account")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.red)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(.top, 8)
        }
    }
}

// MARK: - Supporting Views

private struct ProfileCard<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.red)
                Text(title.uppercased())
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.45))
                    .kerning(1.0)
            }

            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.5)
        )
    }
}

private struct ProfileRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(Color.white.opacity(0.5))
            Spacer()
            Text(value)
                .font(.subheadline)
                .foregroundStyle(Color.white.opacity(0.85))
        }
    }
}

private struct ProfileTextField: View {
    let placeholder: String
    @Binding var text: String

    var body: some View {
        TextField(placeholder, text: $text)
            .font(.subheadline)
            .foregroundStyle(Color.white)
            .tint(Color.red)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

// MARK: - Mail Composer

struct MailComposer: UIViewControllerRepresentable {
    let recipient: String
    let subject: String
    @Binding var isPresented: Bool

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.mailComposeDelegate = context.coordinator
        vc.setToRecipients([recipient])
        vc.setSubject(subject)
        return vc
    }

    func updateUIViewController(_: MFMailComposeViewController, context _: Context) {}

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let parent: MailComposer
        init(_ parent: MailComposer) { self.parent = parent }
        func mailComposeController(
            _ controller: MFMailComposeViewController,
            didFinishWith _: MFMailComposeResult,
            error _: Error?
        ) {
            parent.isPresented = false
        }
    }
}

// MARK: - Auth Sheet

private struct AuthView: View {
    @Environment(AuthService.self) private var authService
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @State private var isSignUp = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 20) {
                    Picker("Mode", selection: $isSignUp) {
                        Text("Sign In").tag(false)
                        Text("Create Account").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    VStack(spacing: 12) {
                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                            .foregroundStyle(Color.white)
                            .tint(Color.red)
                            .padding(14)
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                        SecureField("Password", text: $password)
                            .foregroundStyle(Color.white)
                            .tint(Color.red)
                            .padding(14)
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .padding(.horizontal)

                    if let error = errorMessage ?? authService.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(Color.red.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    Button {
                        Task { await submit() }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.red)
                            if authService.isLoading {
                                ProgressView().tint(Color.white)
                            } else {
                                Text(isSignUp ? "Create Account" : "Sign In")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(Color.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                    }
                    .disabled(authService.isLoading)
                    .padding(.horizontal)

                    Spacer()
                }
                .padding(.top, 24)
            }
            .navigationTitle(isSignUp ? "Create Account" : "Sign In")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.black.opacity(0.92), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.white.opacity(0.6))
                }
            }
        }
        .onChange(of: authService.isAuthenticated) { _, isAuth in
            if isAuth { dismiss() }
        }
    }

    private func submit() async {
        errorMessage = nil
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter your email and password."
            return
        }
        do {
            if isSignUp {
                try await authService.signUp(email: email, password: password)
            } else {
                try await authService.signIn(email: email, password: password)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        ProfileView()
            .environment(AuthService())
            .environment(UserService())
            .environment(GameManager())
            .environment(BackgroundMusicService())
    }
    .preferredColorScheme(.dark)
}
