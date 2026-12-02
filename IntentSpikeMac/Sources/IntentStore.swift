import SwiftUI
import AppKit
import Combine

// One intent at a time. Shared by the menu bar item and the floating card
// so both surfaces always show the same thing.
final class IntentStore: ObservableObject {
    static let shared = IntentStore()

    @Published var intentTitle: String = "Send the email to Priya"
    // Where Finish takes you: an app name ("Google Chrome") or a URL ("https://…", "mailto:").
    @Published var target: String = "Mail"
    @Published var isActive: Bool = false
    @Published var showFloatingCard: Bool = false

    func start() {
        isActive = true
        showFloatingCard = true
    }

    // "Finish" = one click back into the task, routed to THIS intent's target
    // (not a hardcoded app). Give it an app name or a URL.
    //
    // App Sandbox note (required for the Mac App Store): we never enumerate or
    // script other apps. We only hand a target to LaunchServices via NSWorkspace,
    // which is the sanctioned, sandbox-safe way to open a URL or launch/foreground
    // another app. The old path (scanning runningApplications + the deprecated
    // launchApplication(_:)) is not sandbox-compatible and was removed.
    func finish() {
        let t = target.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }

        let ws = NSWorkspace.shared

        // 1) URL target: mailto:, https://, or an app's URL scheme (e.g. "googlechrome://").
        //    Expressing an app target as its URL scheme is the most reliable option
        //    under the sandbox.
        if let url = URL(string: t), let scheme = url.scheme, !scheme.isEmpty {
            ws.open(url)
            return
        }

        // 2) App-name target (e.g. "Google Chrome"): resolve it to the installed app
        //    bundle via a LaunchServices lookup, then ask LaunchServices to open it.
        //    openApplication(at:) brings a running instance to the front, or launches
        //    it if it isn't running. If the name can't be resolved we simply do nothing.
        if let path = ws.fullPath(forApplication: t) {
            ws.openApplication(at: URL(fileURLWithPath: path),
                               configuration: NSWorkspace.OpenConfiguration())
        }
    }

    // "Done" = clear the intent and pull both surfaces down.
    func done() {
        isActive = false
        showFloatingCard = false
    }
}
