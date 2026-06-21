import SwiftUI
import SwiftData

@main
struct MoonShiftApp: App {
    @StateObject private var dataContext = SwiftDataContext.shared
    @StateObject private var purchaseManager = PurchaseManager.shared
    @StateObject private var healthKitManager = HealthKitManager.shared
    @StateObject private var notificationManager = NotificationManager.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(dataContext)
                .environmentObject(purchaseManager)
                .environmentObject(healthKitManager)
                .environmentObject(notificationManager)
                .preferredColorScheme(.dark)
        }
        .modelContainer(dataContext.container)
    }
}

struct RootView: View {
    @EnvironmentObject private var dataContext: SwiftDataContext
    @State private var hasCompletedOnboarding: Bool = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingFlowView(onCompleted: {
                    hasCompletedOnboarding = true
                })
            }
        }
        .onAppear {
            let prefs = dataContext.fetchUserPreferences()
            hasCompletedOnboarding = prefs.hasCompletedOnboarding
        }
    }
}
