import Foundation

// Launch feature flags.
//
// v1 ships Mac-only. Accounts + cross-device sync are built (AccountManager,
// LoginView, Supabase) but OFF until the iPhone app and real queue sync land —
// shipping a "sync" promise that does nothing would mislead users and reviewers.
// Flip `accountsEnabled` to true in the release that turns sync on.
enum Features {
    static let accountsEnabled = false

    // Legal links required for auto-renewable subscriptions (App Store 3.1.2).
    // Privacy policy is hosted on GitHub Pages; Terms uses Apple's standard EULA.
    static let privacyPolicyURL = URL(string: "https://medhaveepravin-cpu.github.io/unADHD/privacy.html")!
    static let termsOfUseURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
}
