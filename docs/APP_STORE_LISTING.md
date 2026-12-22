# unADHD — App Store Connect listing (v1.0, Mac)

Copy-paste ready. Character limits noted in brackets.

---

## App name  [max 30]
**unADHD**

## Subtitle  [max 30]
**Focus on one thing at a time**

## Promotional text  [max 170 — editable anytime without review]
A gentle focus companion for busy brains. Hold one intent at a time, let Una keep it in view, and get one-tap back to the app you need. Now on the Mac App Store.

## Primary category
Productivity

## Secondary category (optional)
Health & Fitness

## Age rating
4+

---

## Description  [max 4000]

unADHD is a calm focus app for people whose attention likes to wander. Instead of one more crowded to-do list, it holds **one intent at a time** — and keeps it gently in front of you until it's done.

Meet **Una**, your focus sprout. Tell Una the one thing you're doing, and she keeps it in view while you work — so when you drift, there's something kind waiting to pull you back.

**One thing at a time**
The Focus screen shows a single current intent — not a wall of tasks. Finish it, and the next one steps up. That's it.

**A floating card that follows you**
Keep your current intent on a small always-on-top card that floats over every app and follows you across spaces. Drag it anywhere. One click on "Finish" drops you straight back into the app the task belongs to.

**Capture from anywhere**
Press a global hotkey (⌃⌥⇧U) from any app to jot — or speak — a new intent without losing your place. Dictation is powered by on-device speech, so your voice never leaves your Mac.

**Finish & open**
Each intent remembers where it lives — Mail, Chrome, Slack, a URL, anything. "Finish & open" takes you right there, so starting is one tap, not a hunt.

**Gentle nudges**
If you drift off task, Una gives a soft, optional nudge — never nagging, never guilt.

**Your queue, when you want it**
Everything you've captured waits in a simple queue you can reorder and clear. The top item is always your focus.

**Private by design**
No account. No tracking. No analytics. Everything stays on your Mac, and speech is transcribed on-device.

**Free, with Pro when you want more**
unADHD is free to use, with up to 10 new intents a day. Upgrade to **unADHD Pro** for unlimited intents — monthly or yearly (with a 7-day free trial), or a one-time lifetime unlock. More Pro features are on the way.

Made for ADHD brains, loved by anyone who wants to do one thing well.

---

## Keywords  [max 100 chars, comma-separated, NO spaces]
```
adhd,focus,productivity,intention,task,todo,concentration,distraction,menubar,mindful,attention,timer
```
(97 chars — tweak freely; don't repeat the app name, and don't use spaces after commas.)

## What's New  [version 1.0]
Hello world 🌱 This is unADHD 1.0 — one calm place to hold one intent at a time. Thanks for being here early; tell us what would help you focus.

---

## Support & marketing URLs
- **Support URL (required):** a web page or mailto. Options: your GitHub Pages site, or a simple page. (Decide with the Privacy Policy hosting — see below.)
- **Privacy Policy URL (required):** https://medhaveepravin-cpu.github.io/unADHD/privacy.html  *(needs GitHub Pages re-enabled — see note)*
- **Marketing URL (optional):** leave blank or your product page.

---

## In-app purchases (create in App Store Connect, submit WITH this build)
Three ways to get Pro — all unlock the same thing (unlimited intents). Product IDs must match the app exactly.

**Auto-renewable subscriptions** — one subscription group ("unADHD Pro"):

| Product ID | Reference name | Price | Duration | Intro offer |
|---|---|---|---|---|
| `com.mvpinnoventures.unadhd.pro.monthly` | Pro Monthly | your choice (e.g. $2.99) | 1 month | 7-day free trial |
| `com.mvpinnoventures.unadhd.pro.yearly`  | Pro Yearly  | your choice (e.g. $19.99) | 1 year  | 7-day free trial |

**Non-consumable** (one-time, created separately — NOT in the subscription group):

| Product ID | Reference name | Price | Type | Intro offer |
|---|---|---|---|---|
| `com.mvpinnoventures.unadhd.pro.lifetime` | Pro Lifetime | your choice (e.g. $39.99) | Non-consumable | — (one-time, no trial) |

Notes:
- The **7-day free trial only applies to the subscriptions** — a free trial is a subscription feature. Lifetime is a straight one-time purchase (you pay once, Pro forever), so it has no trial.
- Each needs a localized display name + description and a price.
- Enroll in the **Small Business Program** (15% commission under $1M/yr) — applies to all three.
- Prices above are placeholders from the local test config; set your real "small" prices in App Store Connect.

---

## App Privacy questionnaire — exact answers

**Does this app collect data?** → **No.**

Reasoning (all true for v1):
- No accounts, no servers that receive your data — intents/settings live only in local storage on the Mac.
- Microphone audio is transcribed **on-device** and never recorded, stored, or transmitted → under Apple's definition (data sent off device), this is **not** "collected."
- No third-party SDKs, no analytics, no advertising, no tracking.
- Purchases are handled by Apple; Apple collects that, not you — you don't declare Apple's own collection.

So the entire App Privacy section is **"Data Not Collected."** (When you later add optional accounts + sync, you'll update this to declare account email + user content, linked to identity, for app functionality.)

Still set the usage-string prompts (already in Info.plist): microphone + speech recognition, for voice capture of intents.

---

## Screenshots — macOS requires 16:10, at least one
Accepted sizes (pick one and be consistent): **1280×800, 1440×900, 2560×1600, or 2880×1800.**
Capture from the running app (⌘⇧4 → space → click window, or full-screen grabs). Suggested shots (up to 10):
1. Focus screen with Una + a current intent
2. The floating card sitting on top of another app (Mail/Chrome)
3. Add screen (capture + "take me to" menu)
4. Queue with a few intents
5. The Pro upgrade screen
