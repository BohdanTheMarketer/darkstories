import Foundation
import Supabase

@Observable
@MainActor
final class AuthService {
    private(set) var currentUser: User?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    var isAuthenticated: Bool { currentUser != nil }
    var userId: UUID? { currentUser?.id }

    init() {
        Task { await observeAuthState() }
    }

    // MARK: - Auth State

    private func observeAuthState() async {
        for await (event, session) in SupabaseClient.shared.auth.authStateChanges {
            switch event {
            case .initialSession, .signedIn, .tokenRefreshed:
                currentUser = session?.user
            case .signedOut, .userDeleted:
                currentUser = nil
            default:
                break
            }
        }
    }

    // MARK: - Sign Up

    func signUp(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        let response = try await SupabaseClient.shared.auth.signUp(
            email: email,
            password: password
        )
        currentUser = response.user
    }

    // MARK: - Sign In

    func signIn(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        let session = try await SupabaseClient.shared.auth.signIn(
            email: email,
            password: password
        )
        currentUser = session.user
    }

    // MARK: - Sign Out

    func signOut() async throws {
        try await SupabaseClient.shared.auth.signOut()
        currentUser = nil
    }

    // MARK: - Reset Password

    func resetPassword(email: String) async throws {
        try await SupabaseClient.shared.auth.resetPasswordForEmail(email)
    }

    // MARK: - Error Handling

    func setError(_ message: String) {
        errorMessage = message
    }

    func clearError() {
        errorMessage = nil
    }
}
