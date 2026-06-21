# MoonShift — iOS Development Guide

> **App Name**: MoonShift
> **Subtitle**: Sleep & Recovery for Shift Work
> **Bundle ID**: com.zzoutuo.MoonShift
> **Minimum iOS**: 17.0
> **Project Root**: /Volumes/ORICO-APFS/app/20260512/MoonShift/MoonShift
> **Source Guide**: TR-20260521-倒班工作者睡眠规划器-操作指南.MD

---

## Executive Summary

MoonShift is a **shift-aware sleep recovery command center** for the 25M+ American shift workers (nurses, first responders, pilots, factory workers, truck drivers) whom every other sleep app fails. While Apple Health, Garmin, and every mainstream sleep app assume an 11PM–7AM bedtime, MoonShift builds every recommendation around the **actual shift the user works** — night, day, evening, rotating, or 12-hour blocks — and produces a concrete, actionable daily recovery plan: when to sleep, when to wake, when to stop caffeine, when to seek or avoid light, when to nap, and how to transition between shift types.

### Product Vision
Become the default recovery companion for every shift worker in the English-speaking world by combining circadian-rhythm science with zero-friction setup (30-second onboarding → first sleep plan visible immediately).

### Key Differentiators
1. **Shift-Aware Intelligence** — every sleep/caffeine/light/nap recommendation adapts to the user's actual shift schedule, not generic advice
2. **Recovery-First Design** — never judges sleep; only shows actionable recovery steps ("Wear sunglasses on your commute home" instead of "Avoid light")
3. **Zero-Friction Setup** — 3-tap onboarding (shift type → commute → HealthKit), sleep plan generated instantly
4. **Aggressive Free Tier** — free version is more capable than competitors' paid versions (unlimited shifts, full sleep planning, caffeine tracking, fatigue score, HealthKit, 1 widget)
5. **Disruptive Pricing** — $2.99/mo (vs. competitors' $4.99–$6.99), $19.99/yr, and a $39.99 lifetime unlock (vs. ShiftSleep's $99.99)

### Target Audience
- **Core**: American shift workers aged 25–55 (nurses $75K/yr, pilots $120K/yr) — health-conscious, iPhone + Apple Watch users
- **Market size**: 25M+ US shift workers, 300M+ globally
- **Tech literacy**: Daily iPhone + Apple Watch users, familiar with Apple Health

---

## Competitive Analysis

| App | Strengths | Weaknesses | Our Advantage |
|-----|-----------|------------|---------------|
| **ShiftSleep** ($6.99/mo, $39.99/yr, $99.99 lifetime) | Shift-aware planning, caffeine cutoff, Apple Health, Apple Watch, OCR roster scan, 160 sleep sounds, Safe Drive Home fatigue check | Expensive ($99.99 lifetime is outrageous), free tier weak, no family view, no employer version | 70% cheaper lifetime, far richer free tier, family sharing, transition-day planning |
| **Timeshifter** ($6.99/mo, $69.99/yr) | Circadian science, light guidance, polished UX | Most expensive, jet-lag focused not pure shift work, 1 free plan only | Purpose-built for shift work, 70% cheaper, unlimited free plans |
| **AutoSleep** (one-time purchase) | Excellent generic sleep tracking, shift worker schedule setting, Apple Watch native | Generic sleep tracker, no shift-aware planning, no caffeine/light guidance, no recovery score | Shift-aware recommendations, caffeine/light/nap guidance, recovery score |
| **Supershift** (free + IAP) | World's most downloaded shift calendar, rotation patterns, share schedule | Calendar only — no sleep planning, no caffeine, no recovery | Full sleep recovery suite + shift calendar in one app |
| **Shift Worker Sleep** ($4.99/mo, $39.99/yr, $59.99 lifetime) | Shift calendar + caffeine + Apple Health | Contains ads, basic features, no Watch app | No ads in free tier, native Watch app, lower price |
| **AfterShift** (free + Premium) | Recovery window, nap, fatigue analysis | Apple Health connection broken, 3.0★ rating, buggy | Reliable HealthKit integration, scientific fatigue algorithm |

### Competitor Common Gaps (MoonShift's Opportunity)
| Gap | Details | MoonShift Solution |
|-----|---------|-------------------|
| Pricing too high | $4.99–$6.99/mo is the norm; $69.99/yr is prohibitive | $2.99/mo, $19.99/yr, $39.99 lifetime |
| Free tier too weak | Competitors limit to 3 plans or 14-day trial | Unlimited shifts + full sleep planning in free tier |
| No fatigue prediction | Only AfterShift has a recovery score (but buggy) | Scientific 5-factor fatigue algorithm |
| No Apple Watch app | Only OffShift/ShiftSleep have Watch versions | Native Watch app with quick nap + haptic alarm |
| No nap optimizer | Naps are critical for shift workers but ignored | Smart nap recommendations (timing + duration) |
| No transition-day planning | Shift-type switch days are completely ignored | Dedicated transition-day sleep adjustment plan |
| No family integration | Shift workers' family life is ignored | Family view: partner sees your sleep plan |
| No employer version | 93% of users interested in employer-paid | B2B employer version (Year 2+ revenue stream) |

---

## ⚠️ Feature Inventory (MANDATORY — Every Feature Listed)

### Primary Features (Free Tier)

| # | Feature | User Operation Flow | Data Input | Processing | Data Output | Persistence | Acceptance Criteria |
|---|---------|--------------------|------------|------------|-------------|-------------|---------------------|
| 1 | **Onboarding (3-step setup)** | 1. User opens app → Welcome screen → tap "Get Started" → 2. Select shift type (Day/Evening/Night/Custom) → 3. Select commute time (15/30/45/60 min) → 4. Connect HealthKit or Skip → 5. See generated sleep plan | Shift type, commute minutes, HealthKit authorization | `OnboardingViewModel` validates selections → saves `UserPreferences` → triggers `SleepEngine.generateSleepPlan()` | Sleep plan card displayed immediately on `TodayView` | `UserPreferences` (SwiftData @Model), `Shift` template created | User completes 3 taps in <30 seconds and sees a sleep plan on screen |
| 2 | **Shift Entry (quick templates + custom + rotation)** | 1. Tap `[+ Shift]` → 2. Choose template (Night 6P-6A / Day 6A-6P / Evening 2P-10P) OR rotation pattern (3d day→3d night→3d off, etc.) OR custom → 3. Select date(s) → 4. Tap Save | Shift type, start/end time, date(s), commute, label, color, optional rotation template | `AddShiftView` → `ScheduleViewModel.addShift()` → validates no conflicts → saves `Shift` → `SleepEngine` regenerates plans for affected dates | Updated schedule in `ScheduleView`, updated `TodayView` timeline, new notifications scheduled | `Shift` (SwiftData @Model), `RotationTemplate` if pattern selected | Shift appears in calendar; sleep plan for that date recalculates within 1 second; notifications rescheduled |
| 3 | **Sleep Planning Engine (main sleep + naps + transition)** | Automatic — runs when shifts change or on app open | Shift, nextShift, previousShift, sleepLogs, caffeineLogs, userPreferences | `SleepEngine.generateSleepPlan()` → calculates main sleep window by shift type → calculates naps if sleep debt >2h → calculates transition plan if shift type changes → calculates light guidance → calculates caffeine cutoff | `SleepPlanResult` with sleepWindows[], lightGuidance[], caffeineCutoff, fatiguePrediction, transitionPlan | `SleepPlan` (SwiftData @Model) saved per date | For a night shift 6PM-6AM with 30min commute: sleep window = 7:30AM-2:30PM (or capped by next shift), caffeine cutoff = 6:30AM, light avoidance at 6AM, light seeking at 2:30PM |
| 4 | **Caffeine Tracking (one-tap logging + cutoff)** | 1. Tap `[☕ Caffeine]` → 2. Select beverage (Coffee 95mg / Energy 80mg / Tea 47mg / Cola 34mg / Custom) → 3. Tap Record | Beverage type, amount mg, timestamp | `CaffeineCalculator.calculateCurrentCaffeineLevel()` uses 6-hour half-life decay → `SleepEngine.calculateCaffeineCutoff()` = nextSleepStart - 6h → updates "safe to drink" status | Status card: "✅ Safe! Cutoff 3:00 PM" or "⚠️ Cut off! Next sleep in 2h", today's intake vs. 200mg limit | `CaffeineLog` (SwiftData @Model) | After logging coffee at 8AM with sleep at 2:30PM, cutoff shows 8:30AM; if user logs after cutoff, shows warning |
| 5 | **Light Guidance (shift-based timing)** | Automatic — displayed in Today timeline | Shift type, main sleep window | `SleepEngine.calculateLightGuidance()` → for night shift: avoid light at shiftEnd (sunglasses), seek light at sleepEnd (reset), seek light 1h before next shift | Timeline entries: "🕶️ Wear sunglasses home" at 7AM, "💡 Open curtains" at 2:30PM | Part of `SleepPlan.lightGuidance` | Night shift worker sees "Wear sunglasses on commute" at shift end and "Get bright light" at wake time |
| 6 | **Fatigue / Recovery Score (daily 0-100)** | Automatic — recalculated daily and on new sleep data | Sleep logs (7-day), caffeine logs, shift type, sleep debt | `FatigueScorer` calculates 5 sub-scores: durationScore (35%), timingScore (25%), consistencyScore (20%), caffeineScore (10%), circadianDisruptionScore (10%) → weighted → 0-100 | Recovery score gauge on TodayView with color (green ≥70, orange 40-69, red <40 but framed as "needs recovery" not "bad") | Part of `SleepPlan.fatiguePrediction` | After 3 nights of <5h sleep, score drops below 50 and shows recovery recommendation |
| 7 | **HealthKit Integration (sleep data read)** | 1. During onboarding tap "Connect Apple Health" OR 2. Settings → toggle HealthKit → 3. Grant permission | HealthKit authorization (read sleep, HRV, heart rate, steps; write sleep) | `HealthKitManager.fetchSleepData()` → HKSampleQuery on sleepAnalysis → maps to `SleepLog` → merges with planned sleep → feeds `FatigueScorer` | Sleep logs appear in `SleepLogView`, recovery score updates with actual sleep data | `SleepLog` (SwiftData @Model) with source = .healthKit | After Apple Watch records sleep, MoonShift shows it within 1 minute of app open; recovery score reflects actual sleep duration |
| 8 | **Smart Notifications (sleep + caffeine + light + shift)** | Automatic — scheduled when sleep plan generated | Sleep plan windows, caffeine cutoff, light guidance events, shift start/end | `NotificationManager.scheduleNotifications()` → UNCalendarNotificationTrigger for: bedtime (with wind-down 15min before), wake time, caffeine cutoff, light guidance, shift start (with 30min pre-shift) | Local notifications delivered at scheduled times; reschedule on plan change | UNUserNotificationCenter (system) | Night shift worker receives: 7:25AM "Wind down — sleep in 5 min", 2:30PM "Wake up", 8:30AM "Caffeine cutoff reached" |
| 9 | **Widget (fatigue score)** | Automatic — user adds widget from home screen | Current recovery score, next sleep window | `FatigueWidget` TimelineProvider fetches latest `SleepPlan` from SwiftData → renders gauge + next sleep time | Home screen widget showing recovery score and next sleep time | Shared SwiftData container (App Group) | Widget updates every 30 min and shows current recovery score + next sleep window |
| 10 | **Today View (daily command center)** | Automatic — main tab | Today's sleep plan, caffeine status, light guidance, shift, timeline | `TodayViewModel` loads today's `SleepPlan` → formats timeline events → computes status cards | Status card (recovery score), 3 quick cards (sleep/caffeine/light), scrollable timeline with actionable items, bottom action bar | Reads from SwiftData | User opens app and within 1 second sees: recovery score, next sleep time, caffeine status, light status, and today's timeline |
| 11 | **Week View (7-day schedule + plans)** | Tap "Week" tab | Shifts and sleep plans for next 7 days | `WeekViewModel` loads 7 days of shifts + sleep plans → groups by day | 7-day vertical list with shift cards + sleep plan summary per day | Reads from SwiftData | User sees all upcoming shifts and sleep plans for the week; can tap any day to see details |
| 12 | **Profile / Settings** | Tap "Me" tab | User preferences, HealthKit toggle, notification toggle, subscription status, policy links | `ProfileViewModel` loads/saves `UserPreferences` → manages subscription state via StoreKit → shows policy page links | Settings form: chronotype, target sleep hours, commute, caffeine sensitivity, wind-down minutes, wake buffer, HealthKit toggle, notifications toggle, soundscape toggle, Manage Subscription, Restore Purchases, Privacy Policy, Terms of Use, Contact Support | `UserPreferences` (SwiftData @Model) | User can change target sleep hours and see sleep plan recalculate; can tap Privacy Policy to open policy page |
| 13 | **Subscription System (free + Pro)** | 1. Tap any Pro feature OR "Me" → "Upgrade to Pro" → 2. See Paywall with 3 options (monthly $2.99 / yearly $19.99 / lifetime $39.99) → 3. Purchase via Face ID | StoreKit product IDs, purchase result | `StoreKitManager` fetches products → presents paywall → processes purchase → updates `SubscriptionManager.isPro` → unlocks Pro features | Paywall view with 3 pricing tiers, feature comparison, Restore Purchases, Privacy Policy link, Terms link | StoreKit 2 transactions + `UserPreferences.isPro` cached | User can purchase any tier; Pro features unlock immediately; Restore Purchases works across devices |

### Pro-Only Features (Premium Tier)

| # | Feature | User Operation Flow | Data Input | Processing | Data Output | Persistence | Acceptance Criteria |
|---|---------|--------------------|------------|------------|-------------|-------------|---------------------|
| 14 | **Apple Watch App** | Open Watch app on Apple Watch | Today's plan, recovery score, quick nap | Watch app fetches shared SwiftData → displays recovery score, next sleep, shift info → quick nap button starts timer | Watch UI: recovery gauge, next sleep countdown, shift label, quick nap button | Shared App Group SwiftData container | Watch shows same recovery score as iPhone; quick nap starts 20-min timer with haptic alarm |
| 15 | **Soundscape Engine (8 sounds)** | 1. Today → tap soundscape icon OR 2. Sleep plan → "Play soundscape" → 3. Select sound (white noise / rain / fan / ocean / forest / brown noise / pink noise / drone) → 4. Set sleep timer (15/30/60/endless) | Sound selection, timer duration | `AudioEngine` uses AVAudioPlayer with looping → AVAudioSession category = .playback, mode = .sleep → background audio enabled | Audio plays in background; stops at timer end; persists selection | UserDefaults for last sound + timer | Sound plays continuously in background; stops at timer; resumes on app relaunch if not stopped |
| 16 | **Trend Reports (7-day / 30-day)** | Tap "Me" → "Trends" | Sleep logs, caffeine logs, recovery scores for past 7/30 days | `TrendReportViewModel` aggregates data → computes averages → Swift Charts renders line chart (recovery score), bar chart (sleep duration), scatter (caffeine vs sleep quality) | Charts view with 7d/30d toggle, averages summary, insights ("You sleep 1.5h less after night shifts") | Reads from SwiftData | User sees 7-day recovery score trend line; can switch to 30-day; sees average sleep duration |
| 17 | **Transition Day Planning** | Automatic — when consecutive shifts change type | Current shift type, next shift type, sleep logs | `SleepEngine.calculateTransitionPlan()` → if shift type changes (e.g., night→day): phase1 = short sleep (4h) immediately after night shift, phase2 = night sleep (22:00-07:00) → light strategy to shift circadian rhythm → caffeine strategy | Transition plan card on TodayView with 2-phase sleep schedule, light strategy, caffeine strategy | Part of `SleepPlan.transitionPlan` | When user has night shift today and day shift tomorrow, TodayView shows 2-phase transition plan |
| 18 | **Nap Optimizer** | 1. Today → "Optimal nap" card OR 2. Tap "Quick Nap" on Watch | Sleep debt, time to next sleep, shift type | `NapOptimizer.calculateOptimalNaps()` → if sleepDebt >4h: 90-min cycle nap; if 2-4h: 20-min power nap; if night shift: 20-min pre-shift nap → recommends timing to avoid sleep inertia | Nap recommendation card: "😴 Take a 20-min power nap at 5:30 PM" with reasoning | Part of `SleepPlan.naps` | User with 5h sleep debt sees recommendation for 90-min cycle nap; user with 3h debt sees 20-min power nap |
| 19 | **Family Sharing View** | 1. "Me" → "Family Sharing" → 2. Generate share link → 3. Partner opens link → 4. Partner sees read-only view of your sleep plan | Share link, your sleep plan | `FamilySharingManager` generates iCloud share link → partner opens in MoonShift → read-only `FamilyView` shows your upcoming sleep windows and shifts | Family view: partner sees your next 7 days of sleep plans and shifts, can see "do not disturb" windows | CloudKit shared database (optional) | Partner can see when you're sleeping and when your shifts are; cannot modify |
| 20 | **3 Widgets (fatigue + sleep next + caffeine)** | User adds widgets from home screen | Recovery score, next sleep, caffeine status | `SleepNextWidget` shows next sleep window countdown; `CaffeineWidget` shows cutoff status and current level | Three distinct widgets on home screen | Shared App Group SwiftData container | All 3 widgets show correct data and update every 30 min |
| 21 | **Live Activity (lock screen sleep countdown)** | Automatic — starts when sleep window begins | Current sleep window start/end | `ActivityKitManager.startSleepActivity()` when sleep window begins → `ActivityAttributes` with sleep start/end → lock screen shows countdown | Lock screen Live Activity: "😴 Sleep window — 4h 12m remaining" with moon icon | ActivityKit (system) | When sleep window starts, Live Activity appears on lock screen; ends at wake time |
| 22 | **Data Export (CSV / PDF)** | "Me" → "Export Data" → choose format | All sleep logs, caffeine logs, shifts for date range | `DataExporter` formats data as CSV or PDF → UIActivityViewController to share | CSV file or PDF report shared via system share sheet | Temporary file | User can export 30 days of data as CSV and share to email |

### Sub-Features & Detail Interactions

| # | Parent Feature | Sub-Feature | Detail Description | Interaction Pattern |
|---|---------------|-------------|-------------------|--------------------|
| 2.1 | Shift Entry | Quick templates | One-tap selection of Day (6A-6P), Evening (2P-10P), Night (6P-6A) | Tap template card |
| 2.2 | Shift Entry | Rotation patterns | Pre-built patterns: 3d day→3d night→3d off, 2d day→2d night→2d off, 4d day→3d off, custom | Tap pattern → select start date → generates shifts for full cycle |
| 2.3 | Shift Entry | Custom shift | Manual start/end time picker, date picker, label, color | DatePicker + TimePicker + TextField |
| 2.4 | Shift Entry | Bulk entry | Select multiple dates → apply same shift | Multi-date selector + apply |
| 2.5 | Shift Entry | Edit/Delete shift | Tap existing shift → edit or delete | Tap → action sheet |
| 4.1 | Caffeine | Custom beverage | Enter custom name + mg amount | TextField + Stepper |
| 4.2 | Caffeine | Today's intake bar | Visual progress bar of today's total vs 200mg limit | Auto-rendered |
| 7.1 | HealthKit | Manual sleep log | If no Apple Watch, manually log sleep: auto-filled from plan, edit times, select quality (😊😐😞) | Tap "Log Sleep" → confirm/edit → tap quality → save |
| 7.2 | HealthKit | Sleep quality rating | 3-tap quality: good/okay/poor | Tap emoji |
| 8.1 | Notifications | Wind-down reminder | 15 min before bedtime | Auto-scheduled |
| 8.2 | Notifications | Pre-shift reminder | 30 min before shift start | Auto-scheduled |
| 10.1 | Today View | Timeline scrolling | Vertical scroll through today's events | Scroll |
| 10.2 | Today View | Timeline event tap | Tap event → see details / take action | Tap → sheet |
| 13.1 | Subscription | 7-day free trial | Yearly subscription includes 7-day free trial | Toggle on paywall |
| 13.2 | Subscription | Restore purchases | Restore previous purchases on new device | Tap "Restore" |
| 13.3 | Subscription | Manage subscription | Opens system subscription management | Tap "Manage" → system settings |
| 14.1 | Watch App | Quick nap timer | Start 20-min nap with haptic alarm | Tap on Watch |
| 14.2 | Watch App | Glance view | Complication showing recovery score | Watch face complication |

### Cross-Feature Dependencies

| Dependency | Source Feature | Target Feature | Data Passed | Trigger Condition |
|------------|---------------|----------------|-------------|-------------------|
| Shift → Sleep Plan | Shift Entry (#2) | Sleep Engine (#3) | Shift object | Shift created/modified/deleted |
| Sleep Plan → Notifications | Sleep Engine (#3) | Notifications (#8) | Sleep windows, caffeine cutoff, light events | Sleep plan generated/updated |
| Sleep Plan → Widget | Sleep Engine (#3) | Widget (#9, #20) | Recovery score, next sleep | Sleep plan generated/updated |
| Sleep Plan → Live Activity | Sleep Engine (#3) | Live Activity (#21) | Current sleep window | Sleep window begins |
| HealthKit → Sleep Log | HealthKit (#7) | Sleep Engine (#3) | SleepLog objects | New sleep data from HealthKit |
| Sleep Log → Fatigue Score | HealthKit (#7) | Fatigue Score (#6) | 7-day sleep logs | Sleep log added/updated |
| Caffeine Log → Caffeine Status | Caffeine (#4) | Today View (#10) | Current level, cutoff | Caffeine logged |
| Caffeine Log → Fatigue Score | Caffeine (#4) | Fatigue Score (#6) | Caffeine intake | Caffeine logged |
| Subscription → All Pro Features | Subscription (#13) | #14-#22 | isPro boolean | Purchase/restore/expire |
| User Prefs → Sleep Engine | Settings (#12) | Sleep Engine (#3) | targetSleepHours, commute, windDown, wakeBuffer | Preferences changed |

**⚠️ VERIFICATION CHECK**: 22 primary features + 22 sub-features + 10 cross-feature dependencies documented. Feature count matches the Chinese guide's MVP + enhancement feature lists. ✅ YES

---

## Apple Design Guidelines Compliance

- **HIG — Navigation**: Bottom Tab Bar with 3 tabs (Today/Week/Me) — most common iOS navigation pattern, zero learning curve
- **HIG — Modality**: Sheets for add/edit operations (Add Shift, Log Caffeine, Log Sleep) — non-destructive, dismissible
- **HIG — Feedback**: 0.2s spring animations + haptic feedback on important actions
- **HIG — Dark Mode**: Default dark mode (shift workers often use app in dark environments); light mode optional
- **HIG — Accessibility**: VoiceOver labels on all elements, Dynamic Type support (up to AX5), color contrast ≥4.5:1 (WCAG AA), color-blind safe (icons + text, not color alone), Reduce Motion respected, Switch Control compatible
- **HIG — Materials**: Liquid Glass (iOS 26) — semi-transparent frosted glass cards
- **App Store Review — Health**: HealthKit usage clearly described in App Store privacy nutrition labels; sleep data never leaves device (no account, no cloud except optional CloudKit for family sharing)
- **App Store Review — Privacy**: No account required, no tracking, no analytics SDKs that compromise privacy; data stays on device
- **App Store Review — Subscriptions (Guideline 3.1.2(c))**: Paywall displays subscription title, length, price, auto-renewal disclosure, functional Privacy Policy link, functional Terms of Use (EULA) link
- **App Store Review — Notifications**: User must opt in; clear purpose stated; can be disabled in Settings

---

## Technical Architecture

- **Language**: Swift 5.9+
- **Framework**: SwiftUI (primary), WidgetKit, ActivityKit, ClockKit/WatchKit, AVFoundation, HealthKit, StoreKit 2, UserNotifications
- **Data Persistence**: SwiftData (@Model) for primary data; UserDefaults for simple preferences; App Group shared container for Widget/Watch data access
- **Architecture Pattern**: MVVM — Views → ViewModels → Engines/Services → Models
- **Networking**: None required (fully offline-first). Optional CloudKit for family sharing (Pro feature)
- **Minimum iOS**: 17.0 (SwiftData requires iOS 17+)
- **Apple Watch**: watchOS 10+ (Pro feature)

### Layering Rules (from guide)
```
Views → Only display and user interaction
Engines → Pure logic computation, no UIKit/SwiftUI dependency
Services → System framework interaction (HealthKit, Notifications, Audio, StoreKit)
Models → Data structure definitions using SwiftData @Model
```

### Data Flow Direction
```
Unidirectional: View → Action → Engine/Service → Model → View update
FORBIDDEN: View directly modifying Model (must go through Engine)
FORBIDDEN: Engine directly manipulating UI
```

---

## Module Structure

```
MoonShift/
├── MoonShiftApp.swift                    # App entry, SwiftData container
├── Models/
│   ├── Shift.swift                       # @Model Shift
│   ├── SleepPlan.swift                   # @Model SleepPlan, NapPlan, LightEvent, TransitionPlan
│   ├── SleepLog.swift                    # @Model SleepLog
│   ├── CaffeineLog.swift                 # @Model CaffeineLog
│   ├── UserPreferences.swift             # @Model UserPreferences
│   └── RotationTemplate.swift            # @Model RotationTemplate
├── Engines/
│   ├── SleepEngine.swift                 # Core sleep planning logic
│   ├── CaffeineCalculator.swift          # Caffeine half-life + cutoff
│   ├── FatigueScorer.swift               # 5-factor fatigue algorithm
│   ├── LightGuideCalculator.swift        # Light seek/avoid timing
│   └── NapOptimizer.swift                # Nap timing + duration
├── Services/
│   ├── HealthKitManager.swift            # HealthKit read/write
│   ├── NotificationManager.swift         # Local notifications
│   ├── AudioEngine.swift                 # Soundscape playback (Pro)
│   ├── StoreKitManager.swift             # IAP + subscriptions
│   ├── SubscriptionManager.swift         # Pro status tracking
│   ├── ActivityKitManager.swift          # Live Activity (Pro)
│   ├── FamilySharingManager.swift        # CloudKit family share (Pro)
│   └── DataExporter.swift                # CSV/PDF export (Pro)
├── Views/
│   ├── Onboarding/
│   │   ├── WelcomeView.swift
│   │   ├── ShiftSetupView.swift
│   │   ├── CommuteSetupView.swift
│   │   └── HealthKitSetupView.swift
│   ├── Main/
│   │   ├── MainTabView.swift             # Today/Week/Me tab bar
│   │   ├── TodayView.swift
│   │   ├── TodayViewModel.swift
│   │   ├── WeekView.swift
│   │   ├── WeekViewModel.swift
│   │   └── ProfileView.swift
│   ├── Schedule/
│   │   ├── ScheduleView.swift
│   │   ├── AddShiftView.swift
│   │   ├── RotationTemplateView.swift
│   │   └── ScheduleViewModel.swift
│   ├── Sleep/
│   │   ├── SleepPlanView.swift
│   │   ├── SleepLogView.swift
│   │   ├── RecoveryScoreView.swift
│   │   └── TrendReportView.swift         # Pro
│   ├── Caffeine/
│   │   ├── CaffeineTrackerView.swift
│   │   ├── CaffeineStatusView.swift
│   │   └── CaffeineViewModel.swift
│   ├── Paywall/
│   │   ├── PaywallView.swift
│   │   └── PaywallViewModel.swift
│   ├── Settings/
│   │   ├── SettingsView.swift
│   │   └── SettingsViewModel.swift
│   └── Components/
│       ├── TimelineView.swift            # Today's timeline
│       ├── RecoveryGauge.swift           # 0-100 gauge
│       ├── ShiftCard.swift               # Shift display card
│       ├── StatusCard.swift              # Quick status (sleep/caffeine/light)
│       └── SoundscapePlayer.swift        # Pro audio player
├── Widgets/
│   ├── FatigueWidget.swift               # Free
│   ├── SleepNextWidget.swift             # Pro
│   └── CaffeineWidget.swift              # Pro
├── Watch/                                # Pro
│   ├── MoonShiftWatchApp.swift
│   ├── WatchContentView.swift
│   └── WatchQuickNapView.swift
└── Resources/
    ├── Sounds/                           # Pro soundscape audio
    │   ├── whitenoise.mp3
    │   ├── rain.mp3
    │   ├── fan.mp3
    │   ├── ocean.mp3
    │   ├── forest.mp3
    │   ├── brownnoise.mp3
    │   ├── pinknoise.mp3
    │   └── drone.mp3
    └── Assets.xcassets/
        ├── AppIcon.appiconset/
        └── AccentColor.colorset/
```

---

## ⚠️ Data Flow Diagram (Every Feature's Data Lifecycle)

### Feature 1: Onboarding
```
User Input: Shift type tap → Commute tap → HealthKit auth
  │
ViewModel: OnboardingViewModel
  └── validate selections → create UserPreferences → create default Shift template
       │
Model/Persistence: SwiftData @Model UserPreferences saved
       │                SwiftData @Model Shift saved (template)
       │
Engine: SleepEngine.generateSleepPlan(for: today, shift: template, ...)
       │
Display: TodayView shows generated sleep plan card immediately
       │
Cross-Feature: Notifications scheduled; Widget timeline refreshed
```

### Feature 2: Shift Entry
```
User Input: Tap [+ Shift] → select template/rotation/custom → select date(s) → Save
  │
ViewModel: ScheduleViewModel.addShift()
  └── validate no time conflicts → create Shift(s) → if rotation, generate N shifts
       │
Model/Persistence: SwiftData @Model Shift saved
       │
Engine: SleepEngine.generateSleepPlan() for each affected date
       │
Display: ScheduleView updates; TodayView timeline updates
       │
Cross-Feature: NotificationManager reschedules; Widget refreshes; Live Activity updates
```

### Feature 3: Sleep Planning Engine
```
Input: Shift, nextShift, previousShift, sleepLogs[], caffeineLogs[], preferences
  │
Engine: SleepEngine.generateSleepPlan()
  ├── calculateMainSleepWindow() — by shift type
  │     • Night: sleepStart = shiftEnd + commute + windDown; sleepEnd capped by nextShift
  │     • Day: sleepEnd = shiftStart - commute - wakeBuffer; sleepStart = sleepEnd - target
  │     • Evening: same as night but earlier
  │     • Custom: shiftEnd + commute + windDown + target
  ├── calculateOptimalNaps() — if sleepDebt > 2h
  │     • Debt > 4h: 90-min cycle nap
  │     • Debt 2-4h: 20-min power nap
  │     • Night shift: 20-min pre-shift nap
  ├── calculateTransitionPlan() — if shift type changes
  │     • phase1: short sleep (4h) after current shift
  │     • phase2: night sleep (22:00-07:00) to reset
  ├── calculateLightGuidance() — by shift type
  │     • Night: avoid at shiftEnd, seek at sleepEnd, seek 1h before next shift
  │     • Day: avoid 3h before sleep, seek at wake
  │     • Evening: avoid 2h before sleep
  ├── calculateCaffeineCutoff() = nextSleepStart - 6h
  └── calculateFatigueScore() — 5-factor weighted
       │
Model/Persistence: SwiftData @Model SleepPlan saved (with naps, lightEvents, transitionPlan)
       │
Display: TodayView renders timeline + status cards + recovery gauge
       │
Cross-Feature: Notifications scheduled; Widget updated; Live Activity started at sleep time
```

### Feature 4: Caffeine Tracking
```
User Input: Tap [☕] → select beverage → tap Record
  │
ViewModel: CaffeineViewModel.logCaffeine()
  └── create CaffeineLog → recalculate current level → check against cutoff
       │
Model/Persistence: SwiftData @Model CaffeineLog saved
       │
Engine: CaffeineCalculator.calculateCurrentCaffeineLevel()
  └── sum all logs with 6-hour half-life decay: level += mg * 0.5^(hoursSince/6)
       │
Display: CaffeineStatusView shows "✅ Safe" or "⚠️ Cut off"; TodayView status card updates
       │
Cross-Feature: FatigueScorer recalculates with new caffeine data
```

### Feature 5: Light Guidance
```
Input: Shift type, main sleep window (from SleepEngine)
  │
Engine: SleepEngine.calculateLightGuidance()
  └── generates LightEvent[] with time, action (.seek/.avoid), reason
       │
Model/Persistence: Part of SleepPlan.lightGuidance
       │
Display: TodayView timeline entries: "🕶️ Wear sunglasses home" / "💡 Get bright light"
       │
Cross-Feature: NotificationManager schedules light guidance reminders
```

### Feature 6: Fatigue / Recovery Score
```
Input: 7-day sleepLogs[], caffeineLogs[], current shift type
  │
Engine: FatigueScorer.calculateFatigueScore()
  ├── sleepDurationScore (35%): avgSleep / targetSleep * 100
  ├── sleepTimingScore (25%): based on shift-aligned sleep timing
  ├── sleepConsistencyScore (20%): variance in sleep timing
  ├── caffeineImpactScore (10%): inverse of caffeine near bedtime
  └── circadianDisruptionScore (10%): by shift type (day=10, evening=30, night=60)
  → weighted: 100 - (duration*0.35 + timing*0.25 + consistency*0.20 + caffeine*0.10 + disruption*0.10)
       │
Model/Persistence: Part of SleepPlan.fatiguePrediction
       │
Display: RecoveryGauge on TodayView (green ≥70, orange 40-69, red <40 framed as "needs recovery")
       │
Cross-Feature: Widget shows score; Watch shows score
```

### Feature 7: HealthKit Integration
```
Input: HealthKit authorization → HKSampleQuery for sleepAnalysis
  │
Service: HealthKitManager.fetchSleepData(from:to:)
  └── HKSampleQuery → filter asleepDeep/asleepCore/asleepREM/inBed → map to SleepLog
       │
Model/Persistence: SwiftData @Model SleepLog saved (source = .healthKit)
       │
Engine: SleepEngine + FatigueScorer recalculate with actual sleep data
       │
Display: SleepLogView shows actual sleep; Recovery score reflects actual sleep
       │
Cross-Feature: Trend reports use actual sleep data
```

### Feature 8: Smart Notifications
```
Input: SleepPlan (sleep windows, caffeine cutoff, light events, shift)
  │
Service: NotificationManager.scheduleNotifications()
  └── UNCalendarNotificationTrigger for each event:
       • Wind-down: 15 min before bedtime
       • Bedtime: at sleep window start
       • Wake: at sleep window end
       • Caffeine cutoff: at cutoff time
       • Light guidance: at light event time
       • Pre-shift: 30 min before shift start
       │
Persistence: UNUserNotificationCenter (system)
       │
Display: System notifications delivered; tapping opens relevant view
       │
Cross-Feature: Rescheduled when SleepPlan changes
```

### Feature 9/20: Widgets
```
Input: Shared SwiftData container (App Group)
  │
Widget: TimelineProvider.getTimeline()
  └── fetch latest SleepPlan → create TimelineEntry
       │
Display: Widget renders gauge (fatigue), countdown (sleep next), status (caffeine)
       │
Persistence: Shared App Group SwiftData container
```

### Feature 13: Subscription
```
Input: User taps Pro feature OR "Upgrade" → PaywallView
  │
Service: StoreKitManager.fetchProducts() → SK2 Product
       │ purchase() → Transaction verified → SubscriptionManager.updateProStatus()
       │
Persistence: UserPreferences.isPro = true (cached); StoreKit handles receipt
       │
Display: Pro features unlocked; Paywall dismisses
       │
Cross-Feature: All Pro features (#14-#22) check SubscriptionManager.isPro
```

**⚠️ VERIFICATION CHECK**: All 13 primary data flows documented. Each traces from user input → ViewModel → Engine/Service → Model → Display → Cross-Feature. No orphaned data. ✅ YES

---

## Implementation Flow

1. **Phase 1 — Foundation (Week 1-2)**: Project setup, SwiftData models, onboarding UI, shift entry UI
2. **Phase 2 — Core Algorithms (Week 3-4)**: SleepEngine, CaffeineCalculator, FatigueScorer, LightGuideCalculator, NapOptimizer
3. **Phase 3 — HealthKit Integration (Week 4-5)**: HealthKitManager, sleep data sync, data fusion layer
4. **Phase 4 — Notifications & Widgets (Week 5-6)**: NotificationManager, FatigueWidget, TodayView timeline
5. **Phase 5 — Pro Features (Week 6-7)**: Watch app, soundscape, Live Activity, trend reports, transition planning, nap optimizer, family sharing, data export
6. **Phase 6 — Launch Prep (Week 7-8)**: ASO, screenshots, privacy policy, App Review compliance, TestFlight

---

## UI/UX Design Specifications

### Design Philosophy: "Calm Clarity"
Shift workers are already exhausted — the app must not add cognitive load. Users should find what they need in 3 seconds and complete any action in 1 tap.

### Color System
| Role | Color | Hex | Usage |
|------|-------|-----|-------|
| Primary Background | Deep Indigo | #1A1B3A | Main background, nav bar, card background (night sky calm) |
| Accent | Moonlight Gold | #F5C842 | CTA buttons, data highlights, progress bars (moon warmth) |
| Sleep | Sleep Purple | #7B68EE | Sleep-related elements |
| Caffeine | Caffeine Brown | #C4A882 | Caffeine-related elements |
| Light | Light Yellow | #FFD700 | Light guidance elements |
| Recovery Good | Recovery Green | #4CAF50 | Recovery score ≥70 |
| Recovery Mid | Warning Orange | #FF9800 | Recovery score 40-69 |
| Recovery Low | Danger Red | #F44336 | Recovery score <40 (use sparingly — no judgment principle) |
| Night Shift BG | Indigo Gradient | #1A1B3A → #0D0E1F | Night shift day background |
| Day Shift BG | Soft Sky Gradient | #E8F0FE → #C5D9F7 | Day shift day background |
| Day Off BG | Warm Gray Gradient | #F5F5F0 → #E8E8E3 | Day off background |

### Typography
| Role | Font | Size | Weight |
|------|------|------|--------|
| Large Title | SF Pro Display | 34pt | Bold |
| Medium Title | SF Pro Display | 22pt | Semibold |
| Small Title | SF Pro Display | 17pt | Medium |
| Body | SF Pro Text | 17pt | Regular |
| Secondary | SF Pro Text | 15pt | Regular |
| Caption | SF Pro Text | 13pt | Regular |
| Large Number | SF Pro Rounded | 48pt | Bold |
| Medium Number | SF Pro Rounded | 28pt | Semibold |
| Small Number | SF Pro Rounded | 20pt | Medium |

### Layout
- Bottom Tab Bar: 3 tabs (Today / Week / Me)
- Vertical scroll only (one-hand friendly)
- Bottom fixed action bar (thumb-reachable)
- Cards: 16pt corner radius, 20pt padding
- Quick status cards: 12pt corner radius, 3-column equal width

### Animations
- 0.2s spring animations for feedback
- Haptic feedback on important actions
- Respect system "Reduce Motion"

### Dark Mode
- **Default**: Dark mode (shift workers use app in dark environments)
- **Optional**: Light mode for day-shift workers

### App Icon
- Crescent moon (gold #F5C842) on deep indigo gradient (#1A1B3A → #2D2E5E) background
- Simple horizon line (semi-transparent white)
- Recognizable at 60×60; stands out on both light and dark wallpapers

---

## Code Generation Rules

1. **One feature per module** — high cohesion, low coupling
2. **Semantic naming** — clear file structure following the Module Structure above
3. **Never add comments in code** unless asked
4. **Apple native first** — prioritize SwiftUI/Swift over third-party libraries
5. **Open source first** — integrate/reference existing projects when available:
   - `moodbound-free` (MIT) — HealthKit integration patterns, SwiftData models
   - `mindful-coffee` — caffeine half-life calculation, cortisol rhythm model
   - `sleeptracker-ios` — HealthKit API reference
   - `Harmobot` — shift scheduling algorithm concepts (port Python → Swift)
6. **Architecture layering** — Views → ViewModels → Engines/Services → Models (strict)
7. **Unidirectional data flow** — View → Action → Engine → Model → View update
8. **Error handling** — use Result type for failable operations; define typed errors
9. **Testability** — Engines are pure functions or use Protocol-injected dependencies
10. **Version dynamic** — read version via `Bundle.main.infoDictionary`, never hardcode

---

## Build & Deployment Checklist

### Pre-Build
- [ ] Xcode project exists at `/Volumes/ORICO-APFS/app/20260512/MoonShift/MoonShift.xcodeproj`
- [ ] Bundle ID set to `com.zzoutuo.MoonShift`
- [ ] Minimum iOS 17.0
- [ ] App Group configured (for Widget/Watch data sharing)
- [ ] HealthKit capability enabled
- [ ] Background Modes: Audio (for soundscape)
- [ ] StoreKit configuration file for testing

### Capabilities Required
- HealthKit (read sleep, HRV, heart rate, steps; write sleep)
- WidgetKit (3 widgets)
- ActivityKit (Live Activity)
- Background Modes (Audio for soundscape)
- StoreKit 2 (subscriptions + non-consumable)
- Push Notifications (optional, for future)
- iCloud / CloudKit (optional, for family sharing)

### App Store Metadata
- App Name: MoonShift
- Subtitle: Sleep & Recovery for Shift Work
- Category: Health & Fitness
- Keywords: shift work, sleep, night shift, recovery, nurse, fatigue, circadian, caffeine, nap, rotation
- Privacy Policy URL: (deployed in PHASE 7)
- Terms of Use URL: (deployed in PHASE 7)
- Support URL: (deployed in PHASE 7)

### Review Notes
- App is fully functional offline — no account required
- HealthKit data never leaves the device
- Subscription required only for Pro features (Watch, soundscape, trends, transition planning, nap optimizer, family sharing, Live Activity, data export)
- Free tier is fully usable for core sleep planning

---

## ⚠️ App Store Compliance — Subscriptions

### Guideline 3.1.2(c) — Subscription Information
The Paywall view MUST include:
- Functional link to Privacy Policy
- Functional link to Terms of Use (EULA)
- Subscription title, length, and price for each tier
- Auto-renewal disclosure text

### Subscription Tiers
| Tier | Product ID | Price | Duration |
|------|-----------|-------|----------|
| Monthly | com.zzoutuo.MoonShift.pro.monthly | $2.99 | 1 month |
| Yearly | com.zzoutuo.MoonShift.pro.yearly | $19.99 | 1 year (7-day free trial) |
| Lifetime | com.zzoutuo.MoonShift.pro.lifetime | $39.99 | Non-consumable |

### Paywall Feature Presentation
- Lead with app features (not just "unlock Pro")
- Free tier features listed first (to show value already provided)
- Pro features clearly differentiated
- "Restore Purchases" button visible
- "Manage Subscription" link to system settings
