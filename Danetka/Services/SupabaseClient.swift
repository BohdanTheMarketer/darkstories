import Foundation
import Supabase

extension SupabaseClient {
    /// Shared Supabase client. Set your project URL and anon key in AppConfig.swift.
    static let shared = SupabaseClient(
        supabaseURL: URL(string: AppConfig.supabaseURL)!,
        supabaseKey: AppConfig.supabaseAnonKey
    )
}
