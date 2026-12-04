# Premium Bricks — Paywall Screen

A single paywall screen built with SwiftUI, based on the provided Figma mockup.

- iOS 16.0+, Xcode 26+
- SwiftUI, no third-party dependencies
- Open `PaywallScreen.xcodeproj`, select any iPhone simulator, press ⌘R. The paywall is the first and only screen.

> **To test all states, open the debug menu by shaking the device.** In the Simulator press **⌃⌘Z** (or **Device → Shake**). The menu is available in Debug builds only (the default when running from Xcode).

## Architecture

**MVVM + protocol-based service.**

```
PaywallScreen/
├── App/            entry point, shows PaywallView right away
├── Models/         Plan, Feature, Toast
├── Services/       PurchaseServiceProtocol, MockPurchaseService, DebugSettings
├── ViewModels/     PaywallViewModel (state, user actions, toasts)
├── Views/          PaywallView + small reusable components
└── Debug/          shake-to-open debug menu (DEBUG builds only)
```

- `PaywallView` is purely declarative: it renders the ViewModel's state and forwards user actions.
- `PaywallViewModel` (`@MainActor ObservableObject`) owns the selected plan, the screen state (`idle / purchasing / restoring / purchased`) and the toast queue. All business logic lives here.
- `PurchaseServiceProtocol` abstracts the purchase layer. The app uses `MockPurchaseService`; a real StoreKit 2 implementation could be dropped in without touching the View or the ViewModel.

**Why MVVM:**
- It's the de facto standard for SwiftUI: `ObservableObject` + `@Published` map naturally to the framework's data flow.
- VIPER, TCA or Clean Architecture would be overkill for a single screen with a handful of actions — lots of boilerplate with no real benefit at this scale.
- MVC is not a good fit: it tends to end up as a Massive View Controller and doesn't map to SwiftUI anyway.

## States

| State | How it looks | How to reach it |
|---|---|---|
| Idle | Monthly plan selected, CTA "Start Free Trial" | App launch |
| Plan switch | Yearly → CTA "Continue", Monthly → "Start Free Trial" | Tap a plan card |
| Loading | Spinner inside the CTA / in place of "Restore Purchases" | Tap CTA or Restore |
| Disabled | Plans, CTA, Restore and Close are disabled while loading; plans/CTA/Restore stay disabled after a successful purchase | During loading / after success |
| Success | Green toast, CTA becomes "Subscribed" | Purchase or restore with the "Success" scenario (default) |
| Error | Red toast, screen returns to idle so the user can retry | Debug menu → "Failure", then purchase or restore |
| Nothing to restore | Neutral toast | Debug menu → "Nothing to restore", then Restore |

Every action also prints a `[Paywall] …` line to the console.

### Debug menu

Shake the device to open it (in the Simulator: **Device → Shake** or **⌃⌘Z**). Available only in Debug builds (the default when running from Xcode).

- **Success** (default) / **Failure** / **Nothing to restore** — result of the next purchase or restore.
- **Reset purchase state** — returns the screen to idle after a successful purchase, so other states can be tested again without relaunching.

The menu is a system `confirmationDialog` on top of the paywall, not a separate screen, so the UI from the mockup stays untouched.

## What was clear / assumptions

Clear: layout, copy, prices, the two plans, the CTA and footer links.

Assumptions:
- **Close (✕) and Terms / Privacy** show a toast, since there are no other screens and no URLs were provided.
- **Notifications** are a custom toast at the top that hides after ~2.5s (tap to dismiss earlier). The mock purchase takes ~1.5s to make the loading state visible.
- **After a successful purchase** the paywall stays on screen with a "Subscribed" CTA.
- **Light mode only** — the mockup has no dark variant.
- **Animations** aren't specified, so only the toast slide-in is animated.
- **Scroll**: the whole screen is in a `ScrollView`, so it scrolls on every device; on small screens like iPhone SE this is how the bottom of the content is reached.
- **Close button** keeps the mockup's 30pt circle but has a 44×44pt tap area (Apple HIG minimum).
- Prices and texts are hardcoded; no localization. Feature icons are close SF Symbols.
- **No tests** (unit or UI) were written, since the task didn't mention them.

## AI usage

I used Claude (Claude Code) as a coding assistant.

- **Developer (me):** made the key decisions — chose the architecture (MVVM), defined the states and screen behavior, decided to add the shake-to-open debug menu, reviewed the code and tested the app.
- **AI:** wrote the code, reviewed it, and tested it by running the app in the Simulator and recording videos of all cases.
