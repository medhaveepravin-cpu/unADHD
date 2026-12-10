import SwiftUI

// Sign in / create account overlay for sync + carrying Pro across devices.
// Optional — only reached from the paywall or the Settings account row.
struct LoginView: View {
    @ObservedObject var store: IntentStore
    @ObservedObject var account = AccountManager.shared

    @State private var mode: Mode = .signIn
    @State private var email = ""
    @State private var password = ""

    enum Mode { case signIn, signUp
        var title: String { self == .signIn ? "Welcome back" : "Create your account" }
        var cta: String { self == .signIn ? "Sign in" : "Create account" }
        var switchPrompt: String { self == .signIn ? "New here? Create an account" : "Already have an account? Sign in" }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.28).ignoresSafeArea().transition(.opacity)
            card.frame(width: 380)
                .transition(.scale(scale: 0.96).combined(with: .opacity))
        }
        .animation(Theme.Motion.gentle, value: mode)
        .animation(Theme.Motion.gentle, value: account.pendingConfirmation)
    }

    private var card: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button { store.showLogin = false } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.subtle)
                }
                .buttonStyle(.plain)
            }
            .padding([.top, .trailing], 14)

            MascotView(size: 72)

            if !account.isConfigured {
                notConfigured
            } else if account.pendingConfirmation {
                confirmation
            } else {
                form
            }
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

    private var form: some View {
        VStack(spacing: Theme.Space.md) {
            Text(mode.title)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.ink)
                .padding(.top, 6)
            Text("Sync your intents across every device.")
                .font(Theme.Typo.callout).foregroundStyle(Theme.subtle)
                .padding(.bottom, 4)

            field(icon: "envelope.fill", placeholder: "Email", text: $email, secure: false)
            field(icon: "lock.fill", placeholder: "Password", text: $password, secure: true)

            if let err = account.lastError {
                Text(err)
                    .font(Theme.Typo.caption)
                    .foregroundStyle(Color(hex: 0xC0392B))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button { submit() } label: {
                HStack(spacing: 8) {
                    if account.working { ProgressView().controlSize(.small) }
                    Text(mode.cta).frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(CapsuleButton(filled: true))
            .disabled(account.working || !canSubmit)

            Button { withAnimation { mode = (mode == .signIn ? .signUp : .signIn); account.lastError = nil } } label: {
                Text(mode.switchPrompt)
                    .font(Theme.Typo.caption).foregroundStyle(Theme.accent)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 20)
    }

    private var confirmation: some View {
        VStack(spacing: Theme.Space.md) {
            Text("Check your email")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.ink).padding(.top, 6)
            Text("We sent a confirmation link to **\(email)**. Tap it, then come back and sign in.")
                .font(Theme.Typo.callout).foregroundStyle(Theme.subtle)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button { account.pendingConfirmation = false; mode = .signIn } label: {
                Text("Back to sign in").frame(maxWidth: .infinity)
            }
            .buttonStyle(CapsuleButton(filled: true))
        }
        .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 20)
    }

    private var notConfigured: some View {
        VStack(spacing: Theme.Space.md) {
            Text("Sync isn't set up yet")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.ink).padding(.top, 6)
            Text("Accounts and cross-device sync are coming soon.")
                .font(Theme.Typo.callout).foregroundStyle(Theme.subtle)
                .multilineTextAlignment(.center)
            Button { store.showLogin = false } label: {
                Text("OK").frame(maxWidth: .infinity)
            }
            .buttonStyle(CapsuleButton(filled: true))
        }
        .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 20)
    }

    private func field(icon: String, placeholder: String, text: Binding<String>, secure: Bool) -> some View {
        HStack(spacing: Theme.Space.sm) {
            Image(systemName: icon).foregroundStyle(Theme.subtle).frame(width: 18)
            Group {
                if secure {
                    SecureField(placeholder, text: text)
                } else {
                    TextField(placeholder, text: text)
                }
            }
            .textFieldStyle(.plain)
            .font(Theme.Typo.body)
            .foregroundStyle(Theme.ink)
            .onSubmit { submit() }
        }
        .padding(Theme.Space.md)
        .innerBox()
    }

    private var canSubmit: Bool {
        email.contains("@") && password.count >= 6
    }

    private func submit() {
        guard canSubmit, !account.working else { return }
        Task {
            switch mode {
            case .signIn: await account.signIn(email: email, password: password)
            case .signUp: await account.signUp(email: email, password: password)
            }
        }
    }
}
