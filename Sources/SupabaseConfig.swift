import Foundation

// Supabase connection for unADHD's account + sync layer.
//
// The anon (publishable) key is PUBLIC by design — it ships in client apps and is
// protected by Row-Level Security on the server. It is safe to commit.
// NEVER put the `service_role` key here: that one is a full-access secret.
enum SupabaseConfig {
    static let url = URL(string: "https://ehnoqerwcbdusdjvdihb.supabase.co")!

    // Project Settings ▸ API ▸ Project API keys ▸ publishable (`sb_publishable_…`)
    // or the legacy `anon` `public` key. PUBLIC by design — safe to commit.
    static let anonKey = "sb_publishable_8eXbTpC0K1n_pxQcGavZdg_vu6esz9L"

    /// True once a real key has been filled in. The account layer stays dormant
    /// (no client, login UI shows a "not set up yet" note) until then, so the app
    /// runs fine before the key is set.
    static var isConfigured: Bool {
        !anonKey.isEmpty && anonKey != "PASTE_YOUR_SUPABASE_ANON_KEY_HERE"
    }
}
