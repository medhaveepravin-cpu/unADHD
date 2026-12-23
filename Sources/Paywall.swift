import SwiftUI
import StoreKit

// The Pro upgrade sheet. Shown as an overlay (like Onboarding) when a free user
// hits the daily cap, or from Settings ▸ Upgrade. Reads products and drives the
// purchase/restore flow through ProStore; entitlement lands back on IntentStore.
struct PaywallView: View {
    @ObservedObject var store: IntentStore
    @ObservedObject var pro = ProStore.shared
    @State private var selected: Product?

    private var benefits: [(String, String)] {
        var items: [(String, String)] = [
            ("infinity", "Unlimited intents — no daily limit"),
            ("sparkles", "Everything in the free app, always"),
        ]
        // Only promise sync once it actually works (post-iPhone).
        if Features.accountsEnabled {
            items.insert(("arrow.triangle.2.circlepath", "Sync across all your devices"), at: 1)
        }
        return items
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.28)
                .ignoresSafeArea()
                .transition(.opacity)
            card
                .frame(width: 390)
                .transition(.scale(scale: 0.96).combined(with: .opacity))
        }
        .animation(Theme.Motion.gentle, value: pro.products.count)
        .onAppear { if selected == nil { selected = defaultProduct } }
        .onChange(of: pro.products.count) { _ in
            if selected == nil { selected = defaultProduct }
        }
    }

    // Default to Yearly — best recurring value, not the highest sticker price.
    private var defaultProduct: Product? {
        pro.products.first(where: { $0.id == ProStore.ProductID.yearly }) ?? pro.products.first
    }

    private var card: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button { store.showPaywall = false } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.subtle)
                }
                .buttonStyle(.plain)
            }
            .padding([.top, .trailing], 14)

            MascotView(size: 76)

            Text("unADHD Pro")
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundStyle(LinearGradient(colors: [Theme.ink, Theme.accent],
                                                startPoint: .topLeading, endPoint: .bottomTrailing))
                .padding(.top, 6)

            Text(Features.accountsEnabled ? "Unlimited focus, on every device."
                                           : "Focus without limits.")
                .font(Theme.Typo.callout)
                .foregroundStyle(Theme.subtle)
                .padding(.top, 4)

            benefitList.padding(.top, 18).padding(.horizontal, 26)

            planList.padding(.top, 20).padding(.horizontal, 24)

            if let err = pro.lastError {
                Text(err)
                    .font(Theme.Typo.caption)
                    .foregroundStyle(Color(hex: 0xC0392B))
                    .multilineTextAlignment(.center)
                    .padding(.top, 10).padding(.horizontal, 26)
            }

            subscribeButton.padding(.top, 16).padding(.horizontal, 24)

            footer.padding(.top, 12).padding(.bottom, 18).padding(.horizontal, 24)
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(LinearGradient(colors: [Theme.cardTop, Theme.cardBottom],
                                     startPoint: .top, endPoint: .bottom))
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Theme.cardStroke, lineWidth: 1))
                .shadow(color: .black.opacity(0.18), radius: 30, y: 12)
        )
    }

    private var benefitList: some View {
        VStack(alignment: .leading, spacing: 11) {
            ForEach(benefits, id: \.0) { icon, text in
                HStack(alignment: .center, spacing: 11) {
                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.accent)
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(Theme.accent.opacity(0.10)))
                    Text(text)
                        .font(Theme.Typo.callout)
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: 0)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var planList: some View {
        if pro.products.isEmpty {
            // No products yet: StoreKit still loading, or (in dev) no .storekit
            // config / App Store Connect products wired up.
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text("Loading plans…")
                    .font(Theme.Typo.caption).foregroundStyle(Theme.subtle)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
        } else {
            VStack(spacing: 10) {
                ForEach(pro.products, id: \.id) { product in
                    planRow(product)
                }
            }
        }
    }

    private func planRow(_ product: Product) -> some View {
        let isSel = selected?.id == product.id
        let intro = pro.introOfferText(for: product)
        return Button { selected = product } label: {
            HStack(spacing: Theme.Space.md) {
                Image(systemName: isSel ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 18))
                    .foregroundStyle(isSel ? Theme.accent : Theme.subtle)
                VStack(alignment: .leading, spacing: 2) {
                    Text(product.displayName.isEmpty ? planFallbackName(product) : product.displayName)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.ink)
                    if !intro.isEmpty {
                        Text(intro)
                            .font(Theme.Typo.caption)
                            .foregroundStyle(Theme.accent)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text(pro.priceText(for: product))
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.ink)
                    Text(pro.periodText(for: product))
                        .font(Theme.Typo.caption)
                        .foregroundStyle(Theme.subtle)
                }
            }
            .padding(Theme.Space.lg)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
                    .fill(isSel ? Theme.accent.opacity(0.08) : Theme.surface)
                    .overlay(RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
                        .stroke(isSel ? Theme.accent : Theme.surfaceStroke,
                                lineWidth: isSel ? 1.5 : 1))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func planFallbackName(_ product: Product) -> String {
        if product.id.contains("lifetime") { return "Lifetime" }
        return product.id.contains("yearly") ? "Yearly" : "Monthly"
    }

    private var subscribeButton: some View {
        Button {
            guard let p = selected ?? pro.products.first else { return }
            Task { await pro.purchase(p) }
        } label: {
            HStack(spacing: 8) {
                if pro.working { ProgressView().controlSize(.small) }
                Text(subscribeTitle).frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(CapsuleButton(filled: true))
        .disabled(pro.working || pro.products.isEmpty)
    }

    private var subscribeTitle: String {
        if let p = selected {
            if pro.isLifetime(p) { return "Unlock Pro forever" }
            if !pro.introOfferText(for: p).isEmpty { return "Start free trial" }
        }
        return "Upgrade to Pro"
    }

    private var footer: some View {
        VStack(spacing: 8) {
            HStack(spacing: 14) {
                Button {
                    Task { await pro.restore() }
                } label: {
                    Text("Restore purchases")
                        .font(Theme.Typo.caption).foregroundStyle(Theme.accent)
                }
                .buttonStyle(.plain)
                .disabled(pro.working)

                if Features.accountsEnabled {
                    Button {
                        store.showPaywall = false
                        store.showLogin = true
                    } label: {
                        Text("Already Pro? Sign in")
                            .font(Theme.Typo.caption).foregroundStyle(Theme.accent)
                    }
                    .buttonStyle(.plain)
                }
            }

            Text(selected.map { pro.isLifetime($0) } == true
                 ? "One-time purchase — yours forever, no subscription."
                 : "Auto-renews until cancelled. Manage or cancel anytime in System Settings ▸ Apple ID ▸ Subscriptions.")
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.subtle)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            // Required for auto-renewable subscriptions (App Store 3.1.2).
            HStack(spacing: 6) {
                Link("Terms of Use", destination: Features.termsOfUseURL)
                Text("·").foregroundStyle(Theme.subtle)
                Link("Privacy Policy", destination: Features.privacyPolicyURL)
            }
            .font(.system(size: 10, weight: .semibold, design: .rounded))
            .tint(Theme.accent)
        }
    }
}
