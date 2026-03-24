import SwiftUI
import StoreKit

struct PaymentPopupView: View {
    @Environment(PaymentService.self) private var paymentService
    @Environment(UserService.self) private var userService
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // Ambient gold glow
            RadialGradient(
                colors: [Color(red: 0.8, green: 0.6, blue: 0.1).opacity(0.18), .clear],
                center: .top,
                startRadius: 0,
                endRadius: 420
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    // Dismiss button
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(Color.white.opacity(0.45))
                        }
                        .padding(.top, 20)
                        .padding(.trailing, 24)
                    }

                    // Hero icon
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color(red: 0.85, green: 0.65, blue: 0.15).opacity(0.35),
                                        Color.clear,
                                    ],
                                    center: .center,
                                    startRadius: 20,
                                    endRadius: 80
                                )
                            )
                            .frame(width: 130, height: 130)

                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 58, weight: .medium))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color(red: 1.0, green: 0.85, blue: 0.35),
                                        Color(red: 0.85, green: 0.55, blue: 0.1),
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .symbolRenderingMode(.hierarchical)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 24)

                    // Title
                    Text("Unlock Everything")
                        .font(.system(size: 30, weight: .bold, design: .default))
                        .foregroundStyle(Color.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    // Description
                    Text("Unlimited access to every story in all categories, plus a curated vault of the most mysterious premium tales.")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundStyle(Color.white.opacity(0.65))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 32)
                        .padding(.top, 10)

                    // Feature list
                    VStack(alignment: .leading, spacing: 12) {
                        FeatureRow(icon: "infinity", text: "Unlimited access to all stories in every category")
                        FeatureRow(icon: "sparkles", text: "50 hand-picked premium mysteries — our deepest, most intriguing cases")
                        FeatureRow(icon: "wand.and.stars", text: "Exclusive Premium Stories collection (Harry Potter & LOTR–inspired)")
                        FeatureRow(icon: "person.2.fill", text: "Family Sharing included")
                        FeatureRow(icon: "arrow.clockwise", text: "One-time purchase — restores on all your devices")
                    }
                    .padding(.horizontal, 32)
                    .padding(.top, 28)
                    .padding(.bottom, 32)

                    // Price badge
                    if let product = paymentService.product {
                        Text("\(product.displayPrice) — Lifetime Access")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color(red: 1.0, green: 0.85, blue: 0.35),
                                        Color(red: 0.85, green: 0.55, blue: 0.1),
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .padding(.bottom, 16)
                    } else {
                        Text("$3.99 — Lifetime Access")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color(red: 1.0, green: 0.85, blue: 0.35))
                            .padding(.bottom, 16)
                    }

                    // Error
                    if let error = paymentService.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(Color.red.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                            .padding(.bottom, 8)
                    }

                    // Unlock button
                    Button {
                        Task { await paymentService.purchase(userService: userService) }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.9, green: 0.7, blue: 0.15),
                                            Color(red: 0.75, green: 0.45, blue: 0.05),
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )

                            if paymentService.isPurchasing {
                                ProgressView()
                                    .tint(Color.black)
                            } else {
                                HStack(spacing: 8) {
                                    Image(systemName: "lock.open.fill")
                                        .font(.system(size: 16, weight: .semibold))
                                    Text("Unlock Now")
                                        .font(.system(size: 17, weight: .bold))
                                }
                                .foregroundStyle(Color.black)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                    }
                    .disabled(paymentService.isPurchasing || paymentService.isRestoring)
                    .padding(.horizontal, 24)

                    // Restore button
                    Button {
                        Task { await paymentService.restorePurchases(userService: userService) }
                    } label: {
                        if paymentService.isRestoring {
                            ProgressView()
                                .tint(Color.white.opacity(0.5))
                                .frame(height: 44)
                        } else {
                            Text("Restore Purchase")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.white.opacity(0.45))
                                .frame(height: 44)
                        }
                    }
                    .disabled(paymentService.isPurchasing || paymentService.isRestoring)
                    .padding(.top, 4)

                    Text("Payment is charged to your Apple ID at confirmation of purchase. The purchase is non-refundable except as required by law.")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.white.opacity(0.28))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.top, 8)
                        .padding(.bottom, 40)
                }
            }
        }
        .onChange(of: paymentService.isPremium) { _, isPremium in
            if isPremium { dismiss() }
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color(red: 1.0, green: 0.8, blue: 0.3))
                .frame(width: 22)

            Text(text)
                .font(.system(size: 14))
                .foregroundStyle(Color.white.opacity(0.75))

            Spacer()
        }
    }
}

#Preview {
    PaymentPopupView()
        .environment(PaymentService())
        .environment(UserService())
        .preferredColorScheme(.dark)
}
