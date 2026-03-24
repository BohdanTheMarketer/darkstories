import Foundation
import Supabase

@Observable
@MainActor
final class UserService {
    private(set) var profile: UserProfile?
    private(set) var billingRecords: [BillingRecord] = []
    private(set) var isLoading = false

    var isPremium: Bool {
        // Also check local override (set after StoreKit restore when offline)
        profile?.isPremium ?? localIsPremium
    }

    var dailyStreak: Int { profile?.dailyStreak ?? 0 }

    private let localPremiumKey = "localIsPremium"
    private var localIsPremium: Bool {
        get { UserDefaults.standard.bool(forKey: localPremiumKey) }
        set { UserDefaults.standard.set(newValue, forKey: localPremiumKey) }
    }

    // MARK: - Load

    func loadProfile(userId: UUID) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let profiles: [UserProfile] = try await SupabaseClient.shared
                .from("profiles")
                .select()
                .eq("id", value: userId.uuidString)
                .limit(1)
                .execute()
                .value
            if let fetched = profiles.first {
                profile = fetched
                if fetched.isPremium { localIsPremium = true }
            } else {
                try await createProfile(userId: userId)
            }
            await loadBillingRecords(userId: userId)
        } catch {
            print("[UserService] loadProfile error: \(error)")
        }
    }

    // MARK: - Update profile fields

    func updateProfile(name: String?, surname: String?) async {
        guard let userId = profile?.id else { return }
        do {
            struct Patch: Encodable {
                let name: String?
                let surname: String?
            }
            try await SupabaseClient.shared
                .from("profiles")
                .update(Patch(name: name, surname: surname))
                .eq("id", value: userId.uuidString)
                .execute()
            profile?.name = name
            profile?.surname = surname
        } catch {
            print("[UserService] updateProfile error: \(error)")
        }
    }

    // MARK: - Daily streak

    func updateStreak() async {
        guard let userId = profile?.id else { return }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastActive = profile?.lastActiveDate.map { calendar.startOfDay(for: $0) }

        var newStreak = profile?.dailyStreak ?? 0
        if let last = lastActive {
            let days = calendar.dateComponents([.day], from: last, to: today).day ?? 0
            switch days {
            case 0: return
            case 1: newStreak += 1
            default: newStreak = 1
            }
        } else {
            newStreak = 1
        }

        do {
            struct StreakPatch: Encodable {
                let daily_streak: Int
                let last_active_date: String
            }
            let iso = ISO8601DateFormatter()
            iso.formatOptions = [.withFullDate]
            try await SupabaseClient.shared
                .from("profiles")
                .update(StreakPatch(daily_streak: newStreak, last_active_date: iso.string(from: today)))
                .eq("id", value: userId.uuidString)
                .execute()
            profile?.dailyStreak = newStreak
            profile?.lastActiveDate = today
        } catch {
            print("[UserService] updateStreak error: \(error)")
        }
    }

    // MARK: - Premium

    func markPremium(transactionId: String, productId: String) async {
        localIsPremium = true
        guard let userId = profile?.id else { return }
        let now = Date()
        do {
            struct PremiumPatch: Encodable {
                let is_premium: Bool
                let premium_purchased_at: String
            }
            let iso = ISO8601DateFormatter()
            try await SupabaseClient.shared
                .from("profiles")
                .update(PremiumPatch(is_premium: true, premium_purchased_at: iso.string(from: now)))
                .eq("id", value: userId.uuidString)
                .execute()

            struct BillingInsert: Encodable {
                let user_id: String
                let transaction_id: String
                let product_id: String
                let purchase_date: String
                let amount: Double
                let currency: String
            }
            let record = BillingInsert(
                user_id: userId.uuidString,
                transaction_id: transactionId,
                product_id: productId,
                purchase_date: iso.string(from: now),
                amount: 3.99,
                currency: "USD"
            )
            try await SupabaseClient.shared
                .from("billing_records")
                .insert(record)
                .execute()

            profile?.isPremium = true
            profile?.premiumPurchasedAt = now
        } catch {
            print("[UserService] markPremium error: \(error)")
        }
    }

    // MARK: - Private helpers

    private func createProfile(userId: UUID) async throws {
        struct NewProfile: Encodable {
            let id: String
        }
        try await SupabaseClient.shared
            .from("profiles")
            .insert(NewProfile(id: userId.uuidString))
            .execute()
        profile = UserProfile(id: userId)
    }

    private func loadBillingRecords(userId: UUID) async {
        do {
            let records: [BillingRecord] = try await SupabaseClient.shared
                .from("billing_records")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("purchase_date", ascending: false)
                .execute()
                .value
            billingRecords = records
        } catch {
            print("[UserService] loadBillingRecords error: \(error)")
        }
    }
}
