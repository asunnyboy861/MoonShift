# Capabilities Configuration

## Analysis
Based on operation guide analysis, MoonShift requires the following capabilities:

### Detected Requirements (from guide keywords)
- "HealthKit" / "健康" / "Apple Health" / "睡眠数据读取" → HealthKit
- "通知" / "提醒" / "notification" → UserNotifications (local)
- "订阅" / "premium" / "Pro" / "购买" → In-App Purchase (StoreKit 2)
- "手表" / "Apple Watch" / "Watch" → Apple Watch (Pro feature, future target)
- "后台" / "background" / "声景" / "audio" → Background Modes (Audio)
- "小组件" / "Widget" → WidgetKit extension (future)
- "Live Activity" → ActivityKit (Pro feature)
- "家庭共享" / "Family" → CloudKit (Pro feature, future)
- "导出" / "Export" → File sharing (no special capability)

## Auto-Configured Capabilities

| Capability | Status | Method |
|------------|--------|--------|
| HealthKit | ✅ Configured | Added `com.apple.developer.healthkit` and `com.apple.developer.healthkit.access` to `MoonShift.entitlements`; added `NSHealthShareUsageDescription` and `NSHealthUpdateUsageDescription` to Info.plist via build settings |
| In-App Purchase | ✅ Configured | Added `com.apple.developer.in-app-payments` to entitlements; StoreKit 2 framework will be linked in code |
| UserNotifications | ✅ Configured | No entitlement needed — uses `UNUserNotificationCenter` (system framework) |
| Background Modes (Audio) | ⏳ Pending Info.plist | Will be configured when soundscape feature is implemented (Pro). Requires `UIBackgroundModes` array with `audio` entry. Code will gracefully degrade (no background audio) until configured. |
| ActivityKit | ✅ No config needed | ActivityKit requires no entitlement — just `import ActivityKit` and `NSSupportsLiveActivities` Info.plist key (will add when Live Activity feature is implemented) |

## Manual Configuration Required

| Capability | Status | Steps |
|------------|--------|-------|
| Apple Watch Target | ⏳ Pending | Requires adding a new watchOS target in Xcode (File → New → Target → Watch App). Cannot be auto-configured via CLI. Will be added when Pro Watch feature is implemented. App works without it. |
| Widget Extension | ⏳ Pending | Requires adding a Widget Extension target in Xcode (File → New → Target → Widget Extension). Will be added when Widget feature is implemented. App works without it. |
| App Group | ⏳ Pending | Required for Widget/Watch data sharing. Will be configured when Widget/Watch targets are added. App works without it (single-process). |
| CloudKit Container | ⏳ Pending | Required for Family Sharing (Pro). Requires Apple Developer portal login to create CloudKit container. Will be configured when Family Sharing is implemented. App works without it (local-only). |
| StoreKit Products | ⏳ Pending | Requires creating IAP products in App Store Connect (cannot be done via CLI). Code uses StoreKit 2 with product IDs: `com.zzoutuo.MoonShift.pro.monthly`, `com.zzoutuo.MoonShift.pro.yearly`, `com.zzoutuo.MoonShift.pro.lifetime`. App handles missing products gracefully. |

## No Configuration Needed
- **Network**: App is fully offline-first; no network capability required
- **Camera/Photos**: Not used
- **Location**: Not used
- **Siri**: Not used
- **Push Notifications**: Using local notifications only (no APNs certificate needed)

## Graceful Degradation
The app is designed to work with **zero manual configuration**:
- HealthKit: App works without health data (manual sleep logging fallback)
- IAP: App works in free tier; Pro features simply unavailable until products configured
- Watch/Widget: App works as iPhone-only until extensions added
- Background Audio: Soundscape only plays in foreground until background mode configured
- CloudKit: Family Sharing unavailable; all other features work locally

## Verification
- Entitlements file created: ✅ `MoonShift/MoonShift.entitlements`
- Info.plist health descriptions added: ✅ via build settings
- Build verification: ✅ PASSED (Build succeeded in 5.6s on iPhone 17 Pro simulator)
