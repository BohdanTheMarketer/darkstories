import Foundation

struct BillingRecord: Codable, Identifiable, Sendable {
    let id: UUID
    let userId: UUID
    let transactionId: String
    let productId: String
    let purchaseDate: Date
    let amount: Double
    let currency: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId        = "user_id"
        case transactionId = "transaction_id"
        case productId     = "product_id"
        case purchaseDate  = "purchase_date"
        case amount
        case currency
    }

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: amount)) ?? "$\(amount)"
    }
}
