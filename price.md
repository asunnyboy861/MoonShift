# Pricing Configuration

## Monetization Model: Freemium Subscription + Lifetime (站内订阅B)

MoonShift uses a **freemium model with aggressive free tier** to maximize user acquisition, monetizing via three Pro tiers: monthly subscription, yearly subscription (with 7-day free trial), and one-time lifetime purchase. This disrupts competitors' $4.99–$6.99/month pricing.

### Strategy Rationale (from guide)
- **49% of users prefer free+ads** — MoonShift's free tier is ad-free and more capable than competitors' paid versions
- **$2.99/month** is below the $3 "impulse buy" threshold (competitors charge $4.99–$6.99)
- **$39.99 lifetime** capitalizes on anti-subscription sentiment (ShiftSleep charges $99.99 lifetime)
- **7-day free trial** on yearly reduces first-payment friction
- **No API/server costs** — pure on-device app, so lifetime purchase is sustainable

---

## Subscription Group

- **Group Name**: MoonShift Pro
- **Group ID**: com.zzoutuo.MoonShift.pro
- **Family Sharing**: Enabled (Pro features share with up to 6 family members)

---

## Subscription Tiers

### 1. Monthly Subscription (Auto-Renewable)

| Field | Value |
|-------|-------|
| **Reference Name** | MoonShift Pro Monthly |
| **Product ID** | `com.zzoutuo.MoonShift.pro.monthly` |
| **Type** | Auto-Renewable Subscription |
| **Price** | $2.99 USD / month |
| **Price Tier** | Tier 2 (US) |
| **Subscription Duration** | 1 Month |
| **Free Trial** | None |
| **Display Name** (≤35 chars) | MoonShift Pro Monthly |
| **Description** (≤55 chars) | Unlock Watch, soundscapes, trends & more |
| **Localization** | English (US) |
| **Family Sharing** | Enabled |

### 2. Yearly Subscription (Auto-Renewable, Best Value)

| Field | Value |
|-------|-------|
| **Reference Name** | MoonShift Pro Yearly |
| **Product ID** | `com.zzoutuo.MoonShift.pro.yearly` |
| **Type** | Auto-Renewable Subscription |
| **Price** | $19.99 USD / year |
| **Price Tier** | Tier 14 (US) |
| **Subscription Duration** | 1 Year |
| **Free Trial** | 7 days (auto-converts to paid) |
| **Display Name** (≤35 chars) | MoonShift Pro Yearly |
| **Description** (≤55 chars) | Best value — 44% off + 7-day free trial |
| **Localization** | English (US) |
| **Family Sharing** | Enabled |
| **Savings vs Monthly** | 44% off ($1.67/month equivalent) |

### 3. Lifetime Purchase (Non-Consumable, Non-Recurring)

| Field | Value |
|-------|-------|
| **Reference Name** | MoonShift Pro Lifetime |
| **Product ID** | `com.zzoutuo.MoonShift.pro.lifetime` |
| **Type** | Non-Consumable In-App Purchase |
| **Price** | $39.99 USD (one-time) |
| **Price Tier** | Tier 28 (US) |
| **Display Name** (≤35 chars) | MoonShift Pro Lifetime |
| **Description** (≤55 chars) | Pay once, unlock Pro forever — no subscription |
| **Localization** | English (US) |
| **Family Sharing** | Enabled |
| **Rationale** | Capitalizes on anti-subscription sentiment; ShiftSleep charges $99.99 for lifetime — MoonShift's $39.99 is 60% cheaper |

---

## Free Tier vs Pro Tier Feature Comparison

### Free Tier (No Account Required)
- ✅ Unlimited shift entry (templates, custom, rotation patterns)
- ✅ Full daily sleep planning (main sleep window + naps)
- ✅ Caffeine tracking with cutoff reminders
- ✅ Light guidance (seek/avoid timing)
- ✅ Daily recovery score (0–100)
- ✅ Smart notifications (bedtime, wake, caffeine, light, shift)
- ✅ HealthKit integration (sleep data read)
- ✅ 1 widget (fatigue score)
- ✅ Onboarding (3-step setup)
- ❌ No ads

### Pro Tier (Monthly / Yearly / Lifetime)
- ✅ **Everything in Free, plus:**
- ✅ Apple Watch app (quick nap, haptic alarm, recovery glance)
- ✅ Soundscape engine (8 sounds: white noise, rain, fan, ocean, forest, brown noise, pink noise, drone)
- ✅ Trend reports (7-day / 30-day charts with insights)
- ✅ Transition day planning (night→day, day→night sleep adjustment)
- ✅ Nap optimizer (smart timing + duration recommendations)
- ✅ Family sharing view (partner sees your sleep plan)
- ✅ 3 widgets (fatigue + sleep next + caffeine)
- ✅ Live Activity (lock screen sleep countdown)
- ✅ Data export (CSV / PDF)
- ✅ No ads (already ad-free)

---

## Paywall Design (App Store Compliant — Guideline 3.1.2(c))

### Required Elements on Paywall
- ✅ Subscription title, length, and price for each tier
- ✅ Auto-renewal disclosure text
- ✅ Functional link to Privacy Policy
- ✅ Functional link to Terms of Use (EULA)
- ✅ Restore Purchases button
- ✅ Manage Subscription link (opens system settings)

### Paywall Copy
```
🌙 Unlock MoonShift Pro

Recover smarter with Pro features:

⌚ Apple Watch App
🎧 8 Sleep Soundscapes
📊 Trend Reports (7 & 30 day)
🔄 Transition Day Planning
😴 Smart Nap Optimizer
👨‍👩‍👧 Family Sharing
📱 3 Home Screen Widgets
🔔 Live Activity
📤 Data Export (CSV/PDF)

Choose your plan:

[ Monthly — $2.99/month ]
[ Yearly — $19.99/year ⭐ Best Value ]
  44% off + 7-day free trial
[ Lifetime — $39.99 once ]
  Pay once, Pro forever

Auto-renews monthly/yearly until cancelled.
Manage in Settings → Apple ID → Subscriptions.

[ Restore Purchases ]   [ Privacy Policy ]   [ Terms of Use ]
```

---

## IAP Implementation Plan (StoreKit 2)

### Product IDs (for code reference)
```swift
enum IAPProductID {
    static let monthly = "com.zzoutuo.MoonShift.pro.monthly"
    static let yearly = "com.zzoutuo.MoonShift.pro.yearly"
    static let lifetime = "com.zzoutuo.MoonShift.pro.lifetime"
}
```

### StoreKit Configuration File
- **File**: `MoonShift/MoonShift/StoreKit/MoonShiftStoreKitConfig.storekit` (for local testing)
- **Products**: 3 (monthly, yearly, lifetime)
- **Subscription Group**: MoonShift Pro

### Required Code Components
1. `StoreKitManager.swift` — fetch products, process purchases, verify transactions
2. `SubscriptionManager.swift` — track Pro status (isPro), listen for transaction updates
3. `PaywallView.swift` — present pricing tiers, handle purchase flow
4. `PaywallViewModel.swift` — manage paywall state
5. Pro feature gating: `SubscriptionManager.shared.isPro` checked before Pro features

### Restore Purchases
- Required by App Store Review Guideline 3.1.1
- Use `Transaction.currentEntitlements` to restore
- Available on Paywall and in Settings

---

## Promotional Strategy (from guide)

| Strategy | Details | Trigger |
|----------|---------|---------|
| 7-day free trial | Yearly subscription only | Default on yearly |
| Nurse's Week promo | May 6–12: 50% off yearly | Time-based (future) |
| Referral reward | Refer 1 friend → 1 week Pro free | User-driven (future) |
| First-install offer | 48h after install: yearly $14.99 | Time-based (future) |
| Student/Military discount | Yearly $9.99 with verification | ID-based (future) |

---

## Revenue Projections (from guide)

### Conservative Year 1
- Free downloads: 50,000
- Pro conversion: 8% → 4,000 Pro users
- Monthly (40%): 1,600 × $2.99 × 6mo avg = $28,704
- Yearly (35%): 1,400 × $19.99 = $27,986
- Lifetime (25%): 1,000 × $39.99 = $39,990
- **Year 1 Total**: ~$96,680

### Optimistic Year 1
- Free downloads: 200,000
- Pro conversion: 10% → 20,000 Pro users
- **Year 1 Total**: ~$483,400

### B2B Employer Version (Year 2+)
- Target: Hospitals, airlines, factories
- Pricing: $1.99/employee/month (bulk discount)
- 10 hospitals × 500 employees = $119,400/year

---

## Policy Pages Required

| Page | Required | Reason |
|------|----------|--------|
| Support Page | ✅ | Contact + subscription management info |
| Privacy Policy | ✅ | HealthKit data, no tracking, on-device storage |
| Terms of Use (EULA) | ✅ | **Required for subscription apps** — auto-renewal terms, cancellation |

**Total Policy Pages**: 3

---

## Apple IAP Compliance Checklist

- [x] Auto-renewal terms will be included in Terms of Use
- [x] Cancellation instructions will be included in Terms
- [x] Pricing clearly stated on Paywall ($2.99/mo, $19.99/yr, $39.99 lifetime)
- [x] 7-day free trial terms included for yearly subscription
- [x] Restore Purchases functionality will be implemented
- [x] Privacy Policy link on Paywall (functional)
- [x] Terms of Use link on Paywall (functional)
- [x] Manage Subscription link on Paywall (opens system settings)
- [x] Family Sharing enabled for all Pro tiers
- [x] No dark patterns — user can dismiss Paywall at any time
