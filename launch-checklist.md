# MoonShift — Manual Configuration Checklist

This document lists ONLY the items that the user (developer) must manually configure to make the app fully functional after download. These items cannot be automated by code generation.

**All backend services, API keys, and capabilities have been auto-configured.** The only remaining manual steps are App Store submission-related (which require Apple Developer portal access).

---

## AUTO-CONFIGURED (No Action Needed)

The following have been automatically configured by the ios-app-developer workflow:

| Item | Status | Details |
|------|--------|---------|
| GitHub Repository | ✅ Created | https://github.com/asunnyboy861/MoonShift |
| GitHub Pages | ✅ Enabled | https://asunnyboy861.github.io/MoonShift/ |
| Privacy Policy Page | ✅ Deployed | https://asunnyboy861.github.io/MoonShift/privacy.html |
| Terms of Use Page | ✅ Deployed | https://asunnyboy861.github.io/MoonShift/terms.html |
| Support Page | ✅ Deployed | https://asunnyboy861.github.io/MoonShift/support.html |
| Contact Support Backend | ✅ Active | https://feedback-board.iocompile67692.workers.dev/api/feedback |
| Contact Email | ✅ Configured | iocompile67692@gmail.com |
| App Icon | ✅ Generated | Assets.xcassets/AppIcon.appiconset |
| HealthKit Capability | ✅ Enabled | Entitlements + Info.plist descriptions |
| In-App Purchase Capability | ✅ Enabled | Entitlements configured |
| StoreKit 2 Integration | ✅ Coded | PurchaseManager with 3 products |
| Bundle ID | ✅ Configured | com.zzoutuo.MoonShift |
| Deployment Target | ✅ iOS 17.0 | Configured in project.pbxproj |
| SwiftData Models | ✅ Coded | Shift, SleepPlan, SleepLog, CaffeineLog, UserPreferences |
| Sleep Engine | ✅ Coded | SleepEngine with all algorithms |
| HealthKit Manager | ✅ Coded | HealthKitManager with auth + read/write |
| Notification Manager | ✅ Coded | NotificationManager with all reminder types |
| Policy Page URLs in App | ✅ Coded | SettingsView + PaywallView reference asunnyboy861 |
| Feedback Backend URL in App | ✅ Coded | ContactSupportView uses correct endpoint |

---

## MANUAL CONFIGURATION REQUIRED

These items require Apple Developer portal access or App Store Connect, which cannot be automated:

### 1. App Store Connect — Create App Record

- [ ] Go to https://appstoreconnect.apple.com
- [ ] My Apps → + → New App
- [ ] Name: MoonShift
- [ ] Primary Language: English (U.S.)
- [ ] Bundle ID: com.zzoutuo.MoonShift
- [ ] SKU: MoonShift2026
- [ ] Full Access: Enable

### 2. App Store Connect — Configure In-App Purchases

- [ ] App → Monetization → In-App Purchases
- [ ] Create 3 products:
  - **Monthly Subscription**
    - Product ID: `com.zzoutuo.MoonShift.pro.monthly`
    - Type: Auto-Renewable Subscription
    - Price: $2.99 USD
    - Subscription Group: "MoonShift Pro"
    - Duration: 1 Month
  - **Yearly Subscription**
    - Product ID: `com.zzoutuo.MoonShift.pro.yearly`
    - Type: Auto-Renewable Subscription
    - Price: $19.99 USD
    - Subscription Group: "MoonShift Pro"
    - Duration: 1 Year
    - Free Trial: 7 days
  - **Lifetime Purchase**
    - Product ID: `com.zzoutuo.MoonShift.pro.lifetime`
    - Type: Non-Consumable
    - Price: $39.99 USD
- [ ] Add localized descriptions for each product
- [ ] Submit for review

### 3. App Store Connect — Enter Metadata

- [ ] Use `keytext.md` as reference
- [ ] Copy Promotional Text, Description, Keywords, What's New
- [ ] Categories: Health & Fitness (primary), Medical (secondary)
- [ ] Content Rating: 4+
- [ ] Privacy Policy URL: https://asunnyboy861.github.io/MoonShift/privacy.html
- [ ] Terms of Use URL: https://asunnyboy861.github.io/MoonShift/terms.html
- [ ] Support URL: https://asunnyboy861.github.io/MoonShift/support.html

### 4. App Store Connect — App Store Screenshots

- [ ] Required: 6.7" iPhone (iPhone 15 Pro Max) — 1290x2796px
- [ ] Required: 6.5" iPhone (iPhone 11 Pro Max) — 1242x2688px
- [ ] Take screenshots using Xcode or Simulator
- [ ] Suggested screens:
  1. Today view with recovery gauge
  2. Sleep plan card with timeline
  3. Caffeine tracker
  4. Week view
  5. Paywall
  6. Settings/HealthKit integration

### 5. Apple Developer — Verify Bundle ID

- [ ] Go to https://developer.apple.com/account/resources/identifiers/list
- [ ] Verify `com.zzoutuo.MoonShift` exists with HealthKit + IAP capabilities

### 6. Testing Before Submission

- [ ] Test In-App Purchases with Sandbox Tester
- [ ] Test HealthKit on real device with Apple Watch
- [ ] Test notifications on lock screen
- [ ] Test on multiple iPhone sizes

---

## SUMMARY

| Priority | Task | Where |
|----------|------|-------|
| 🔴 Critical | Create App Store Connect record | appstoreconnect.apple.com |
| 🔴 Critical | Configure 3 IAP products | App Store Connect |
| 🔴 Critical | Take App Store screenshots | Xcode/Simulator |
| 🟡 Important | Enter App Store metadata | App Store Connect |
| 🟡 Important | Test IAP with Sandbox | App Store Connect |
| 🟢 Optional | Test on real device | Physical iPhone |

**All code-level configuration is complete.** The app is ready for App Store submission after the above manual steps are completed in Apple's portals.
