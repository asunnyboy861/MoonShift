import Foundation
import StoreKit
import Combine

@MainActor
final class PurchaseManager: ObservableObject {
    static let shared = PurchaseManager()

    @Published var isPro: Bool = false
    @Published var products: [Product] = []
    @Published var isLoading = false
    @Published var loadError: String?

    enum ProductID {
        static let monthly = "com.zzoutuo.MoonShift.pro.monthly"
        static let yearly = "com.zzoutuo.MoonShift.pro.yearly"
        static let lifetime = "com.zzoutuo.MoonShift.pro.lifetime"

        static let all: Set<String> = [monthly, yearly, lifetime]
    }

    private var transactionListener: Task<Void, Never>?

    private init() {
        transactionListener = listenForTransactions()
        Task {
            await loadProducts()
            await checkPurchased()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    func loadProducts() async {
        isLoading = true
        loadError = nil
        do {
            let storeProducts = try await Product.products(for: ProductID.all)
            products = storeProducts.sorted { $0.price < $1.price }
            isLoading = false
        } catch {
            loadError = "Unable to load purchase options."
            isLoading = false
        }
    }

    func purchase(_ product: Product) async -> Bool {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await checkPurchased()
                    await transaction.finish()
                    return true
                }
            case .userCancelled, .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            loadError = "Purchase failed: \(error.localizedDescription)"
        }
        return false
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await checkPurchased()
        } catch {
            loadError = "Restore failed: \(error.localizedDescription)"
        }
    }

    private func checkPurchased() async {
        var hasPro = false

        if let result = await Transaction.currentEntitlement(for: ProductID.monthly) {
            if case .verified(let transaction) = result, transaction.revocationDate == nil {
                hasPro = true
            }
        }

        if let result = await Transaction.currentEntitlement(for: ProductID.yearly) {
            if case .verified(let transaction) = result, transaction.revocationDate == nil {
                hasPro = true
            }
        }

        if let result = await Transaction.currentEntitlement(for: ProductID.lifetime) {
            if case .verified(let transaction) = result, transaction.revocationDate == nil {
                hasPro = true
            }
        }

        isPro = hasPro
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    Task { @MainActor [weak self] in
                        await self?.checkPurchased()
                    }
                }
            }
        }
    }

    var monthlyProduct: Product? {
        products.first { $0.id == ProductID.monthly }
    }

    var yearlyProduct: Product? {
        products.first { $0.id == ProductID.yearly }
    }

    var lifetimeProduct: Product? {
        products.first { $0.id == ProductID.lifetime }
    }
}
