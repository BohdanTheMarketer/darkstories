import Foundation
import StoreKit

@Observable
@MainActor
final class PaymentService {
    private(set) var product: Product?
    private(set) var isPremium = false
    private(set) var isPurchasing = false
    private(set) var isRestoring = false
    private(set) var errorMessage: String?

    nonisolated(unsafe) private var transactionListenerTask: Task<Void, Never>?

    init() {
        transactionListenerTask = listenForTransactions()
        Task {
            await loadProduct()
            await restoreExistingPurchases()
        }
    }

    deinit {
        transactionListenerTask?.cancel()
    }

    // MARK: - Load

    func loadProduct() async {
        do {
            let products = try await Product.products(for: [AppConfig.premiumProductID])
            product = products.first
        } catch {
            print("[PaymentService] loadProduct error: \(error)")
        }
    }

    // MARK: - Purchase

    func purchase(userService: UserService? = nil) async {
        guard let product else {
            errorMessage = "Premium product unavailable. Try again later."
            return
        }
        isPurchasing = true
        errorMessage = nil
        defer { isPurchasing = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await finalize(transaction: transaction, userService: userService)
                await transaction.finish()
            case .userCancelled:
                break
            case .pending:
                errorMessage = "Purchase is pending approval."
            @unknown default:
                break
            }
        } catch {
            errorMessage = "Purchase failed: \(error.localizedDescription)"
        }
    }

    // MARK: - Restore

    func restorePurchases(userService: UserService? = nil) async {
        isRestoring = true
        errorMessage = nil
        defer { isRestoring = false }
        do {
            try await AppStore.sync()
            await restoreExistingPurchases(userService: userService)
        } catch {
            errorMessage = "Restore failed: \(error.localizedDescription)"
        }
    }

    /// Checks current entitlements without forcing a purchase flow.
    func checkExistingPurchase(userService: UserService? = nil) async {
        await restoreExistingPurchases(userService: userService)
    }

    // MARK: - Private

    private func restoreExistingPurchases(userService: UserService? = nil) async {
        var hasEntitlement = false
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  transaction.productID == AppConfig.premiumProductID,
                  transaction.revocationDate == nil else { continue }
            hasEntitlement = true
            await finalize(transaction: transaction, userService: userService)
        }
        // currentEntitlements leaves out refunded (revoked) purchases, so a refund now locks Premium again.
        if !hasEntitlement {
            isPremium = false
        }
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard case .verified(let transaction) = result,
                      transaction.productID == AppConfig.premiumProductID else { continue }
                // A refund arrives here as a transaction with a revocation date.
                let active = transaction.revocationDate == nil
                await MainActor.run {
                    self?.isPremium = active
                }
                await transaction.finish()
            }
        }
    }

    private func finalize(transaction: Transaction, userService: UserService?) async {
        isPremium = true
        if let userService, !userService.isPremium {
            await userService.markPremium(
                transactionId: String(transaction.id),
                productId: transaction.productID
            )
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let value):
            return value
        }
    }
}
