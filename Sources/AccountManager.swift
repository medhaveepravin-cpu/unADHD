import Foundation
import Combine
import Supabase

// The account layer: Supabase email/password auth, session restore, and reading
// the account's Pro status so it follows the user across platforms.
//
// Accounts are OPTIONAL. The free app never requires one — this only comes into
// play when a user signs in to sync / carry Pro across devices. When Pro is read
// from the server it is pushed into IntentStore.setServerEntitlement, where it is
// OR'd with the Apple IAP entitlement (see ProStore).
@MainActor
final class AccountManager: ObservableObject {
    static let shared = AccountManager()

    @Published private(set) var email: String?
    @Published private(set) var signedIn = false
    @Published private(set) var working = false
    /// Set after sign-up when the project requires email confirmation.
    @Published var pendingConfirmation = false
    @Published var lastError: String?

    private let client: SupabaseClient?

    var isConfigured: Bool { SupabaseConfig.isConfigured }

    private init() {
        if SupabaseConfig.isConfigured {
            client = SupabaseClient(supabaseURL: SupabaseConfig.url,
                                    supabaseKey: SupabaseConfig.anonKey)
        } else {
            client = nil
        }
        Task { await restore() }
    }

    // MARK: Session

    /// Restore a saved session at launch and refresh entitlement.
    func restore() async {
        guard let client else { return }
        do {
            let session = try await client.auth.session
            await apply(user: session.user)
        } catch {
            signedIn = false
            email = nil
            IntentStore.shared.setServerEntitlement(false)
        }
    }

    func signIn(email e: String, password p: String) async {
        guard let client else { return }
        working = true; lastError = nil; defer { working = false }
        do {
            let session = try await client.auth.signIn(email: e, password: p)
            await apply(user: session.user)
            IntentStore.shared.showLogin = false
        } catch {
            lastError = friendly(error)
        }
    }

    func signUp(email e: String, password p: String) async {
        guard let client else { return }
        working = true; lastError = nil; pendingConfirmation = false; defer { working = false }
        do {
            let response = try await client.auth.signUp(email: e, password: p)
            if let session = response.session {
                await apply(user: session.user)
                IntentStore.shared.showLogin = false
            } else {
                // Email confirmation is on for this project — no session yet.
                pendingConfirmation = true
            }
        } catch {
            lastError = friendly(error)
        }
    }

    func signOut() async {
        guard let client else { return }
        working = true; defer { working = false }
        try? await client.auth.signOut()
        signedIn = false
        email = nil
        IntentStore.shared.setServerEntitlement(false)
    }

    // MARK: Entitlement

    private func apply(user: User) async {
        signedIn = true
        email = user.email
        await refreshEntitlement(userID: user.id)
    }

    /// Read `profiles.is_pro` for this account and feed it into IntentStore.
    private func refreshEntitlement(userID: UUID) async {
        guard let client else { return }
        do {
            let rows: [ProfileRow] = try await client
                .from("profiles")
                .select("is_pro")
                .eq("id", value: userID.uuidString)
                .execute()
                .value
            IntentStore.shared.setServerEntitlement(rows.first?.is_pro ?? false)
        } catch {
            // A missing profile row just means "not Pro on the server yet".
            NSLog("unADHD: profile fetch failed — \(error.localizedDescription)")
            IntentStore.shared.setServerEntitlement(false)
        }
    }

    private func friendly(_ error: Error) -> String {
        let msg = error.localizedDescription
        if msg.localizedCaseInsensitiveContains("invalid") { return "Wrong email or password." }
        if msg.localizedCaseInsensitiveContains("already") { return "That email already has an account — try signing in." }
        return "Something went wrong. Please try again."
    }
}

private struct ProfileRow: Decodable { let is_pro: Bool }
