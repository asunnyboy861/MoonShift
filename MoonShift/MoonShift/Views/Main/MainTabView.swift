import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView()
                .tabItem {
                    Label("Today", systemImage: "moon.stars.fill")
                }
                .tag(0)

            WeekView()
                .tabItem {
                    Label("Week", systemImage: "calendar")
                }
                .tag(1)

            SettingsView()
                .tabItem {
                    Label("Me", systemImage: "person.crop.circle")
                }
                .tag(2)
        }
        .tint(Color.moonlightGold)
    }
}
