# MoonShift — Manual Configuration Checklist

This document lists ONLY the items that the user (developer) must manually configure to make the app fully functional after download. These items cannot be automated by code generation.

---

## CRITICAL — Must Configure Before App Store Submission

### 1. App Store Connect Setup

- [ ] **Create App Record in App Store Connect**
  - Go to https://appstoreconnect.apple.com
  - My Apps → + → New App
  - Name: MoonShift
  - Primary Language: English (U.S.)
  - Bundle ID: com.zzoutuo.MoonShift (from your Apple Developer account)
  - SKU: MoonShift2026
  - Full Access: Enable

- [ ] **Configure In-App Purchases in App Store Connect**
  - Go to App → Monetization → In-App Purchases
  - Create 3 products:
    - **Monthly Subscription**
      - Product ID: `com.zzoutuo.MoonShift.pro.monthly`
      - Type: Auto-Renewable Subscription
      - Price: $2.99 USD (Price Tier 17)
      - Subscription Group: "MoonShift Pro"
      - Reference Name: "Pro Monthly"
      - Subscription Duration: 1 Month
    - **Yearly Subscription**
      - Product ID: `com.zzoutuo.MoonShift.pro.yearly`
      - Type: Auto-Renewable Subscription
      - Price: $19.99 USD (Price Tier 87)
      - Subscription Group: "MoonShift Pro"
      - Reference Name: "Pro Yearly"
      - Subscription Duration: 1 Year
      - Free Trial: 7 days
    - **Lifetime Purchase**
      - Product ID: `com.zzoutuo.MoonShift.pro.lifetime`
      - Type: Non-Consumable
      - Price: $39.99 USD (Price Tier 138)
      - Reference Name: "Pro Lifetime"
  - Add localized descriptions for each product
  - Submit for review (wait for "Ready to Submit" status)

- [ ] **Create Subscription Group**
  - App Store Connect → Monetization → Subscriptions
  - Create Subscription Group: "MoonShift Pro"
  - Add Monthly and Yearly products to this group
  - Add a localized description for the subscription group

- [ ] **App Store Screenshots**
  - Required: 6.7" iPhone (iPhone 15 Pro Max) — 1290x2796px
  - Required: 6.5" iPhone (iPhone 11 Pro Max) — 1242x2688px
  - Required: iPad 12.9" (if supporting iPad) — 2048x2732px
  - Take screenshots using Xcode or Simulator
  - Suggested screens:
    1. Today view with recovery gauge
    2. Sleep plan card with timeline
    3. Caffeine tracker
    4. Week view
    5. Paywall
    6. Settings/HealthKit integration

- [ ] **App Preview Video (Optional but Recommended)**
  - 15-30 second preview showing key features
  - Resolution: 1290x2796px (6.7" iPhone)

### 2. Apple Developer Account Configuration

- [ ] **Verify Bundle ID is Registered**
  - Go to https://developer.apple.com/account/resources/identifiers/list
  - Verify `com.zzoutuo.MoonShift` exists
  - Capabilities enabled:
    - HealthKit ✅
    - In-App Purchase ✅
  - App Groups: Not required

- [ ] **Signing & Capabilities in Xcode**
  - Open MoonShift.xcodeproj in Xcode
  - Select MoonShift target → Signing & Capabilities
  - Team: Your Apple Developer Team (JP4TN5PTS3)
  - Bundle Identifier: com.zzoutuo.MoonShift
  - Automatically manage signing: ✅
  - Verify HealthKit capability is added
  - Verify In-App Purchase capability is added

### 3. Backend Services (Optional but Recommended)

- [ ] **Contact Support Backend (Cloudflare Worker)**
  - The app's Contact Support form submits to: `https://feedback-worker.zzoutuo.workers.dev/api/feedback`
  - Create a Cloudflare Worker at this URL that:
    - Accepts POST requests with JSON body: `{name, email, subject, message, app_name}`
    - Forwards to your email (e.g., via Mailgun, SendGrid, or Resend)
    - Returns 200 OK on success
  - Sample Worker code:
    ```javascript
    export default {
      async fetch(request, env) {
        if (request.method === 'OPTIONS') {
          return new Response(null, { headers: corsHeaders });
        }
        if (request.method === 'POST') {
          const data = await request.json();
          // Forward to email service (Mailgun/SendGrid/Resend)
          // Example using Resend:
          await fetch('https://api.resend.com/emails', {
            method: 'POST',
            headers: {
              'Authorization': `Bearer ${env.RESEND_API_KEY}`,
              'Content-Type': 'application/json'
            },
            body: JSON.stringify({
              from: 'feedback@zzoutuo.com',
              to: 'support@zzoutuo.com',
              subject: `[MoonShift] ${data.subject}`,
              html: `<p><strong>From:</strong> ${data.name} (${data.email})</p><p><strong>Subject:</strong> ${data.subject}</p><p><strong>Message:</strong></p><p>${data.message}</p>`
            })
          });
          return new Response(JSON.stringify({success: true}), {
            headers: { ...corsHeaders, 'Content-Type': 'application/json' }
          });
        }
        return new Response('Not Found', { status: 404 });
      }
    };
    ```
  - If you don't set up the backend, the Contact Support form will show an error, but the app will still function. Users can still email you directly.

- [ ] **Support Email Address**
  - Set up: support@zzoutuo.com (or your preferred email)
  - Update the email address in:
    - `docs/privacy.html`
    - `docs/terms.html`
    - `docs/support.html`
  - Update the Cloudflare Worker URL in `ContactSupportView.swift` if different

### 4. GitHub Repository & Pages

- [ ] **Create GitHub Repository**
  - Go to https://github.com/new
  - Name: MoonShift
  - Description: "MoonShift - Sleep & Recovery for Shift Work"
  - Public
  - Don't initialize with README
  - Push local repository:
    ```bash
    cd /Volumes/ORICO-APFS/app/20260512/MoonShift
    git remote add origin https://github.com/asunnyboy861/MoonShift.git
    git push -u origin main
    ```

- [ ] **Enable GitHub Pages**
  - Go to repository Settings → Pages
  - Source: GitHub Actions
  - The `.github/workflows/deploy-pages.yml` will automatically deploy on push
  - Verify pages are accessible at:
    - https://asunnyboy861.github.io/MoonShift/privacy.html
    - https://asunnyboy861.github.io/MoonShift/terms.html
    - https://asunnyboy861.github.io/MoonShift/support.html

- [ ] **Update URLs in App**
  - If your GitHub username is different from `asunnyboy861`, update:
    - `SettingsView.swift`: `githubUser` constant
    - `PaywallView.swift`: `githubUser` constant
    - `keytext.md`: Review Notes URLs

### 5. App Store Metadata

- [ ] **Upload App Icon**
  - App Store Connect → App Information → App Icon
  - Upload 1024x1024px icon (already in Assets.xcassets)

- [ ] **Enter App Store Metadata**
  - Use `keytext.md` as reference
  - Copy Promotional Text, Description, Keywords, What's New
  - Set categories: Health & Fitness (primary), Medical (secondary)
  - Set content rating: 4+
  - Set age rating answers (no objectionable content)

- [ ] **Add App Review Notes**
  - Copy from `keytext.md` → App Review Notes section
  - Include test account info (if any)
  - Include HealthKit usage explanation

- [ ] **Privacy Policy URL**
  - Enter: https://asunnyboy861.github.io/MoonShift/privacy.html

- [ ] **Terms of Use URL**
  - Enter: https://asunnyboy861.github.io/MoonShift/terms.html

- [ ] **Support URL**
  - Enter: https://asunnyboy861.github.io/MoonShift/support.html

### 6. HealthKit Configuration

- [ ] **Verify Info.plist HealthKit Usage Descriptions**
  - `NSHealthShareUsageDescription`: "MoonShift reads your sleep data from Apple Health to provide personalized recovery scores and sleep plans tailored to your shift work schedule."
  - `NSHealthUpdateUsageDescription`: "MoonShift can write your planned sleep windows to Apple Health so your sleep schedule syncs with your Apple Watch and other health apps."
  - Both are already configured in the project.

- [ ] **Verify Entitlements**
  - `MoonShift.entitlements` should include:
    - `com.apple.developer.healthkit`: true
    - `com.apple.developer.healthkit.access`: array with sleep analysis
  - Already configured.

### 7. Testing Before Submission

- [ ] **Test In-App Purchases**
  - Use a Sandbox Tester account (App Store Connect → Users and Access → Sandbox → Testers)
  - Test monthly, yearly, and lifetime purchases
  - Test restore purchases
  - Verify Pro features unlock after purchase

- [ ] **Test HealthKit Integration**
  - Test on a real device with Apple Watch (simulator has limited HealthKit support)
  - Verify sleep data syncs from Apple Health
  - Verify sleep plans are written back to Apple Health
  - Test revoking HealthKit access in Settings

- [ ] **Test Notifications**
  - Verify wind-down, bedtime, wake-up, caffeine cutoff, and light guidance notifications fire
  - Test on lock screen and with Do Not Disturb

- [ ] **Test on Multiple Devices**
  - iPhone (various sizes)
  - iPad (if supporting)
  - Different iOS versions (17.0+)

### 8. Optional Enhancements (Future Versions)

- [ ] **Apple Watch App** (Pro feature)
  - Create a watchOS target
  - Implement quick nap, haptic alarm, recovery glance
  - This is mentioned in Paywall but not yet implemented

- [ ] **WidgetKit Widgets** (Pro feature)
  - Create 3 widgets: fatigue score, next sleep, caffeine status
  - This is mentioned in Paywall but not yet implemented

- [ ] **Live Activity** (Pro feature)
  - Implement lock screen sleep countdown
  - This is mentioned in Paywall but not yet implemented

- [ ] **Soundscapes** (Pro feature)
  - Add 8 sleep soundscapes (white noise, rain, fan, ocean, etc.)
  - This is mentioned in Paywall but not yet implemented

- [ ] **Trend Reports** (Pro feature)
  - Add 7-day and 30-day charts
  - This is mentioned in Paywall but not yet implemented

- [ ] **Data Export** (Pro feature)
  - Add CSV and PDF export
  - This is mentioned in Paywall but not yet implemented

- [ ] **Family Sharing** (Pro feature)
  - Allow partner to see sleep plan
  - This is mentioned in Paywall but not yet implemented

---

## Summary of Critical Actions

| Priority | Task | Where |
|----------|------|-------|
| 🔴 Critical | Create App Store Connect record | appstoreconnect.apple.com |
| 🔴 Critical | Configure 3 IAP products | App Store Connect |
| 🔴 Critical | Register Bundle ID with HealthKit + IAP | developer.apple.com |
| 🔴 Critical | Take App Store screenshots | Xcode/Simulator |
| 🟡 Important | Create GitHub repo & enable Pages | github.com |
| 🟡 Important | Set up Cloudflare Worker for support | Cloudflare Dashboard |
| 🟡 Important | Set up support email | Email provider |
| 🟢 Optional | Implement Watch app | Xcode |
| 🟢 Optional | Implement widgets | Xcode |
| 🟢 Optional | Implement Live Activity | Xcode |

---

## Contact

If you need help with any of these steps, contact: support@zzoutuo.com
