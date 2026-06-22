import SwiftUI
import StoreKit
import Combine

@MainActor
final class PaywallViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var purchaseError: String?
    @Published var purchaseSuccess = false

    private let purchaseManager = PurchaseManager.shared

    var monthlyProduct: Product? { purchaseManager.monthlyProduct }
    var yearlyProduct: Product? { purchaseManager.yearlyProduct }
    var lifetimeProduct: Product? { purchaseManager.lifetimeProduct }

    func purchase(_ product: Product) async {
        isLoading = true
        purchaseError = nil
        let success = await purchaseManager.purchase(product)
        isLoading = false
        if success {
            purchaseSuccess = true
        } else {
            purchaseError = purchaseManager.loadError
        }
    }

    func restorePurchases() async {
        isLoading = true
        await purchaseManager.restorePurchases()
        isLoading = false
        if purchaseManager.isPro {
            purchaseSuccess = true
        }
    }
}

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = PaywallViewModel()
    @EnvironmentObject private var purchaseManager: PurchaseManager

    let githubUser: String = "asunnyboy861"
    let appName: String = "MoonShift"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 12) {
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(Color.moonlightGold)

                        Text("Unlock MoonShift Pro")
                            .font(.largeTitle.bold())
                            .foregroundStyle(Color.white)

                        Text("Recover smarter with Pro features.")
                            .font(.subheadline)
                            .foregroundStyle(Color.secondary)
                    }
                    .padding(.top, 16)

                    VStack(alignment: .leading, spacing: 12) {
                        FeatureRow(icon: "applewatch", title: "Apple Watch App", desc: "Quick nap, haptic alarm, recovery glance")
                        FeatureRow(icon: "speaker.wave.2.fill", title: "8 Sleep Soundscapes", desc: "White noise, rain, fan, ocean, and more")
                        FeatureRow(icon: "chart.line.uptrend.xyaxis", title: "Trend Reports", desc: "7-day & 30-day charts with insights")
                        FeatureRow(icon: "arrow.triangle.swap", title: "Transition Day Planning", desc: "Smart sleep adjustment between shift types")
                        FeatureRow(icon: "moon.zzz.fill", title: "Nap Optimizer", desc: "Smart timing and duration recommendations")
                        FeatureRow(icon: "person.2.fill", title: "Family Sharing", desc: "Partner sees your sleep plan")
                        FeatureRow(icon: "rectangle.stack.fill", title: "3 Home Screen Widgets", desc: "Fatigue, sleep next, caffeine status")
                        FeatureRow(icon: "livephoto", title: "Live Activity", desc: "Lock screen sleep countdown")
                        FeatureRow(icon: "square.and.arrow.up", title: "Data Export", desc: "CSV and PDF export")
                    }
                    .padding(.horizontal)

                    VStack(spacing: 12) {
                        if let product = viewModel.monthlyProduct {
                            PurchaseButton(
                                product: product,
                                label: "Monthly",
                                priceText: product.displayPrice,
                                sublabel: "per month",
                                isHighlighted: false,
                                isLoading: viewModel.isLoading
                            ) {
                                Task { await viewModel.purchase(product) }
                            }
                        }

                        if let product = viewModel.yearlyProduct {
                            PurchaseButton(
                                product: product,
                                label: "Yearly — Best Value",
                                priceText: product.displayPrice,
                                sublabel: "per year • 7-day free trial • 44% off",
                                isHighlighted: true,
                                isLoading: viewModel.isLoading
                            ) {
                                Task { await viewModel.purchase(product) }
                            }
                        }

                        if let product = viewModel.lifetimeProduct {
                            PurchaseButton(
                                product: product,
                                label: "Lifetime",
                                priceText: product.displayPrice,
                                sublabel: "Pay once, Pro forever",
                                isHighlighted: false,
                                isLoading: viewModel.isLoading
                            ) {
                                Task { await viewModel.purchase(product) }
                            }
                        }

                        if viewModel.isLoading {
                            ProgressView()
                                .tint(Color.moonlightGold)
                        }

                        if let error = viewModel.purchaseError {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(Color.recoveryMid)
                        }

                        Button {
                            Task { await viewModel.restorePurchases() }
                        } label: {
                            Text("Restore Purchases")
                                .font(.subheadline)
                                .foregroundStyle(Color.moonlightGold)
                        }
                        .accessibilityLabel("Restore previous purchases")
                    }
                    .padding(.horizontal)

                    VStack(spacing: 8) {
                        Text("Subscription automatically renews unless canceled at least 24 hours before the end of the current period. Manage in Settings → Apple ID → Subscriptions.")
                            .font(.caption2)
                            .foregroundStyle(Color.secondary)
                            .multilineTextAlignment(.center)

                        HStack(spacing: 16) {
                            Link("Privacy Policy", destination: URL(string: "https://\(githubUser).github.io/\(appName)/privacy.html")!)
                                .font(.caption2)
                                .foregroundStyle(Color.moonlightGold)
                            Link("Terms of Use", destination: URL(string: "https://\(githubUser).github.io/\(appName)/terms.html")!)
                                .font(.caption2)
                                .foregroundStyle(Color.moonlightGold)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
            }
            .background(Color.nightIndigoDeep.ignoresSafeArea())
            .navigationTitle("MoonShift Pro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.secondary)
                    }
                    .accessibilityLabel("Close paywall")
                }
            }
            .onChange(of: viewModel.purchaseSuccess) { _, success in
                if success {
                    dismiss()
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let desc: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color.moonlightGold)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.white)
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
            }
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.recoveryGood)
        }
        .padding(12)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct PurchaseButton: View {
    let product: Product
    let label: String
    let priceText: String
    let sublabel: String
    let isHighlighted: Bool
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(label)
                        .font(.headline)
                        .foregroundStyle(isHighlighted ? Color.nightIndigo : Color.white)
                    Text(sublabel)
                        .font(.caption)
                        .foregroundStyle(isHighlighted ? Color.nightIndigo.opacity(0.8) : Color.secondary)
                }
                Spacer()
                Text(priceText)
                    .font(.title3.bold())
                    .foregroundStyle(isHighlighted ? Color.nightIndigo : Color.moonlightGold)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isHighlighted ? Color.moonlightGold : Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isHighlighted ? Color.moonlightGold : Color.white.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .accessibilityLabel("\(label), \(priceText)")
    }
}
