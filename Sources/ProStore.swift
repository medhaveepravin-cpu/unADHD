import StoreKit
import Combine

// MARK: - unADHD Pro entitlement (Apple In-App Purchase, StoreKit 2)
//
// Owns everything about whether this user has Pro *on this Apple device*:
// loads the subscription products, runs the purchase/restore flows, and watches
// Apple's transaction stream so the entitlement stays live (renewals, refunds,
// Ask-to-Buy approvals, purchases made on another Apple device).
//
// It is deliberately the single source of truth for Apple-side entitlement. The
// rest of the app never touches StoreKit — it reads `IntentStore.isPro`, which
// this type keeps in sync. When cross-platform sync (Supabase) lands, the server
// becomes the source of truth and sets `isPro` too; the two simply OR together
// (Pro bought on Apple OR Pro recorded on your account → Pro everywhere).
@MainActor
final class ProStore: ObservableObject {
    static let shared = ProStore()

    // Product identifiers. These must match the products you create in
    // App Store Connect *and* the ids in Store.storekit (used for local testing).
    enum ProductID {
        static let monthly  = "com.mvpinnoventures.unadhd.pro.monthly"
        static let yearly   = "com.mvpinnoventures.unadhd.pro.yearly"
        static let lifetime = "com.mvpinnoventures.unadhd.pro.lifetime"  // one-time, non-consumable
        static let all: [String] = [monthly, yearly, lifetime]
    }

    /// Lifetime is a one-time purchase (non-consumable), not a subscription.
    func isLifetime(_ product: Product) -> Bool { product.id == ProductID.lifetime }

    /// The purchasable subscriptions, cheapest first. Empty until loaded.
    @Published private(set) var products: [Product] = []
    /// True while a purchase/restore is in flight (drives spinner / disables buttons).
    @Published private(set) var working = false
    /// Set when the last purchase could not complete, for a gentle inline message.
    @Published var lastError: String?

    private var updatesTask: Task<Void, Never>?

    private init() {
        // Begin listening before anything else so we never miss a transaction that
        // arrives during launch (e.g. a renewal, or a purchase approved elsewhere).
        updatesTask = listenForTransactions()
        Task {
            await loadProducts()
            await refreshEntitlement()
        }
    }

    deinit { updatesTask?.cancel() }

    // MARK: Loading

    func loadProducts() async {
        do {
            let fetched = try await Product.products(for: ProductID.all)
            products = fetched.sorted { $0.price < $1.price }
        } catch {
            NSLog("unADHD: failed to load products — \(error.localizedDescription)")
        }
    }

    /// Recompute Apple-side entitlement from the current verified transactions.
    /// Writes the result into IntentStore so the whole app sees it.
    func refreshEntitlement() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            guard case .verified(let txn) = result else { continue }
            if ProductID.all.contains(txn.productID), txn.revocationDate == nil {
                active = true
            }
        }
        IntentStore.shared.setAppleEntitlement(active)
    }

    // MARK: Purchase / restore

    func purchase(_ product: Product) async {
        working = true
        lastError = nil
        defer { working = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let txn) = verification else {
                    lastError = "That purchase couldn't be verified."
                    return
                }
                await txn.finish()
                await refreshEntitlement()
                if IntentStore.shared.isPro { IntentStore.shared.showPaywall = false }
            case .userCancelled:
                break                                   // silent — user backed out
            case .pending:
                lastError = "Waiting for approval — you'll get Pro once it's confirmed."
            @unknown default:
                break
            }
        } catch {
            lastError = "Purchase failed. Please try again."
            NSLog("unADHD: purchase error — \(error.localizedDescription)")
        }
    }

    /// Restore on a new device, or after a reinstall.
    func restore() async {
        working = true
        lastError = nil
        defer { working = false }
        do {
            try await AppStore.sync()                   // pulls the user's transactions
            await refreshEntitlement()
            if !IntentStore.shared.isPro {
                lastError = "No active subscription found on this Apple ID."
            } else {
                IntentStore.shared.showPaywall = false
            }
        } catch {
            lastError = "Couldn't restore right now. Please try again."
            NSLog("unADHD: restore error — \(error.localizedDescription)")
        }
    }

    // MARK: Transaction stream

    private func listenForTransactions() -> Task<Void, Never> {
        Task(priority: .background) { [weak self] in
            for await result in Transaction.updates {
                guard case .verified(let txn) = result else { continue }
                await txn.finish()
                await self?.refreshEntitlement()
            }
        }
    }

    // MARK: Display helpers

    /// The subscription's own localized price string ("$2.99"), from StoreKit.
    func priceText(for product: Product) -> String { product.displayPrice }

    /// "/month" or "/year" for the renewal period; "one-time" for lifetime.
    func periodText(for product: Product) -> String {
        guard let period = product.subscription?.subscriptionPeriod else {
            return isLifetime(product) ? "one-time" : ""
        }
        switch period.unit {
        case .day:   return period.value == 7 ? "/week" : "/\(period.value) days"
        case .week:  return "/week"
        case .month: return period.value == 1 ? "/month" : "/\(period.value) months"
        case .year:  return "/year"
        @unknown default: return ""
        }
    }

    /// A short intro-offer line ("7-day free trial"), when the product has one the
    /// user is eligible for. Empty otherwise.
    func introOfferText(for product: Product) -> String {
        guard let offer = product.subscription?.introductoryOffer else { return "" }
        let n = offer.period.value
        let unit: String
        switch offer.period.unit {
        case .day:   unit = n == 1 ? "day" : "days"
        case .week:  unit = n == 1 ? "week" : "weeks"
        case .month: unit = n == 1 ? "month" : "months"
        case .year:  unit = n == 1 ? "year" : "years"
        @unknown default: unit = "days"
        }
        switch offer.paymentMode {
        case .freeTrial: return "\(n)-\(unit) free trial"
        default:         return "Intro price for \(n) \(unit)"
        }
    }
}
