# Intent Spike (Mac) — App Store submission runbook

Bundle ID: `com.mvpinnoventures.intentspike` · Team: MVP Innoventures · Min macOS: 13.0

## 0. Prerequisites (one-time)
- [ ] **Xcode** installed (full app, from the Mac App Store).
- [ ] Signed in to Apple Developer Program as MVP Innoventures.
- [ ] In Xcode ▸ Settings ▸ Accounts, add your Apple ID and confirm the MVP Innoventures team shows.

## 1. Open & configure the project
```bash
open IntentSpikeMac.xcodeproj
```
- [ ] Select the **IntentSpikeMac** target ▸ **Signing & Capabilities**.
- [ ] Tick **Automatically manage signing**, set **Team = MVP Innoventures**.
- [ ] Confirm **App Sandbox** capability is present (it is, via `IntentSpikeMac.entitlements`).
- [ ] Build & run locally (⌘R) to confirm it works signed.

> The project is generated from `project.yml` with XcodeGen. If you change `project.yml`,
> regenerate with `xcodegen generate`. You can also just edit in Xcode and ignore XcodeGen.

## 2. App Store Connect record
At https://appstoreconnect.apple.com ▸ Apps ▸ **+** ▸ New App:
- [ ] Platform **macOS**, Name **Intent Spike** (must be globally unique — have a backup name),
      Primary language, Bundle ID `com.mvpinnoventures.intentspike`, SKU (any string, e.g. `intentspike-mac`).
- [ ] Fill: category (Productivity), price (Free?), privacy policy URL, support URL.
- [ ] **App Privacy** questionnaire (this app stores one intent locally, no tracking → "Data Not Collected" is likely correct — verify).
- [ ] Screenshots (macOS requires at least one, 1280×800 or 2560×1600, etc.).

## 3. Archive & upload
- [ ] In Xcode, set the run destination to **My Mac** (or "Any Mac").
- [ ] Bump **CURRENT_PROJECT_VERSION** (build number) for every new upload.
- [ ] **Product ▸ Archive**.
- [ ] In the Organizer: **Distribute App ▸ App Store Connect ▸ Upload**.
- [ ] Wait for it to finish processing in App Store Connect (a few min–1 hr).

## 4. Submit for review
- [ ] In App Store Connect, attach the processed build to the version.
- [ ] Complete "What's New", review notes, contact info.
- [ ] **Add for Review ▸ Submit**.

## ⚠️ Known issue to resolve before submit: the "Finish" action
`Sources/IntentStore.swift` → `finish()` launches/activates arbitrary apps by name
(`NSWorkspace.launchApplication`). The App Sandbox restricts this, and the API is deprecated.
For the sandboxed App Store build, targets should be **URL schemes** (`mailto:`, `https://`, app URL
schemes) rather than raw app names. Decide: adapt `finish()` to URL targets (recommended for MAS),
or ship this build via Developer ID + notarization instead (no sandbox).
