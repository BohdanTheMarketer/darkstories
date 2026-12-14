import Foundation

/// Central configuration – replace the placeholder values with your real Supabase
/// project URL and anon key before running the app.
enum AppConfig {
    // ─── Supabase ─────────────────────────────────────────────────────────────
    /// Supabase project URL
    static let supabaseURL = "https://dohdlnhbskdillsskqxa.supabase.co"

    /// Supabase publishable/anon key (safe to ship in client apps)
    static let supabaseAnonKey = "sb_publishable_4TxvBGeA0R8VTaaeNqM5qw_RwORHUI-"

    // ─── StoreKit ─────────────────────────────────────────────────────────────
    static let premiumProductID = "com.danetka.premium.lifetime"

    /// Free players get this many stories in every regular category (catalog order). Premium Stories are never free.
    static let freeStoriesPerCategory = 2

    // ─── Support ──────────────────────────────────────────────────────────────
    static let supportEmail = "support@danetka.app"
    static let supportSubject = "Dark Stories Support Request"
}
