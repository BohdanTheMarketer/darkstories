import Foundation

struct UserProfile: Codable, Identifiable, Sendable {
    let id: UUID
    var name: String?
    var surname: String?
    var email: String?
    var dailyStreak: Int
    var lastActiveDate: Date?
    var isPremium: Bool
    var premiumPurchasedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case surname
        case email
        case dailyStreak       = "daily_streak"
        case lastActiveDate    = "last_active_date"
        case isPremium         = "is_premium"
        case premiumPurchasedAt = "premium_purchased_at"
    }

    init(
        id: UUID,
        name: String? = nil,
        surname: String? = nil,
        email: String? = nil,
        dailyStreak: Int = 0,
        lastActiveDate: Date? = nil,
        isPremium: Bool = false,
        premiumPurchasedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.surname = surname
        self.email = email
        self.dailyStreak = dailyStreak
        self.lastActiveDate = lastActiveDate
        self.isPremium = isPremium
        self.premiumPurchasedAt = premiumPurchasedAt
    }

    var displayName: String {
        let parts = [name, surname].compactMap { $0?.nilIfEmpty }
        return parts.isEmpty ? "Anonymous" : parts.joined(separator: " ")
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
