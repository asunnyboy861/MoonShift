import SwiftUI
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var isPro: Bool = false
    @Published var preferences: UserPreferences = UserPreferences()
    @Published var healthKitAuthorized = false

    private let purchaseManager = PurchaseManager.shared
    private let dataContext = SwiftDataContext.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        purchaseManager.$isPro
            .receive(on: RunLoop.main)
            .assign(to: &$isPro)

        loadPreferences()
    }

    func loadPreferences() {
        preferences = dataContext.fetchUserPreferences()
    }

    func savePreferences() {
        preferences.updatedAt = Date()
        dataContext.save()
    }

    func toggleHealthKit(_ enabled: Bool) {
        preferences.healthKitEnabled = enabled
        savePreferences()
        if enabled {
            Task {
                let success = await HealthKitManager.shared.requestAuthorization()
                await MainActor.run {
                    healthKitAuthorized = success
                    if success {
                        Task { await HealthKitManager.shared.syncSleepLogs(context: dataContext.context) }
                    }
                }
            }
        }
    }

    func toggleNotifications(_ enabled: Bool) {
        preferences.notificationsEnabled = enabled
        savePreferences()
        if enabled {
            Task {
                _ = await NotificationManager.shared.requestAuthorization()
            }
        }
    }
}

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @EnvironmentObject private var purchaseManager: PurchaseManager
    @State private var showingPaywall = false
    @State private var showingContactSupport = false
    @State private var showingHealthKitInfo = false

    let githubUser: String = "asunnyboy861"
    let appName: String = "MoonShift"

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            Form {
                proSection

                scheduleSection

                healthSection

                notificationsSection

                supportSection

                legalSection

                aboutSection
            }
            .scrollContentBackground(.hidden)
            .background(Color.nightIndigoDeep.ignoresSafeArea())
            .navigationTitle("Me")
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .sheet(isPresented: $showingContactSupport) {
                ContactSupportView()
            }
            .sheet(isPresented: $showingHealthKitInfo) {
                HealthKitInfoView()
            }
        }
    }

    private var proSection: some View {
        Section {
            if viewModel.isPro {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(Color.moonlightGold)
                    Text("Pro Active")
                        .font(.headline)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
            } else {
                Button {
                    showingPaywall = true
                } label: {
                    HStack {
                        Image(systemName: "moon.stars.fill")
                            .foregroundStyle(Color.moonlightGold)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Upgrade to Pro")
                                .font(.headline)
                                .foregroundStyle(Color.white)
                            Text("Unlock Watch, soundscapes, trends & more")
                                .font(.caption)
                                .foregroundStyle(Color.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(Color.secondary)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Upgrade to Pro")
            }

            Button {
                Task { await purchaseManager.restorePurchases() }
            } label: {
                Text("Restore Purchases")
                    .foregroundStyle(Color.moonlightGold)
            }
            .accessibilityLabel("Restore previous purchases")
        } header: {
            Text("Subscription")
        }
    }

    private var scheduleSection: some View {
        Section {
            Picker("Chronotype", selection: Binding(
                get: { viewModel.preferences.chronotype },
                set: { newValue in
                    viewModel.preferences.chronotype = newValue
                    viewModel.savePreferences()
                }
            )) {
                ForEach(Chronotype.allCases) { type in
                    Text(type.displayName).tag(type)
                }
            }

            HStack {
                Text("Target Sleep")
                Spacer()
                Text("\(String(format: "%.1f", viewModel.preferences.targetSleepHours)) h")
                    .foregroundStyle(Color.secondary)
            }

            Picker("Caffeine Sensitivity", selection: Binding(
                get: { viewModel.preferences.caffeineSensitivity },
                set: { newValue in
                    viewModel.preferences.caffeineSensitivity = newValue
                    viewModel.savePreferences()
                }
            )) {
                ForEach(CaffeineSensitivity.allCases) { s in
                    Text(s.displayName).tag(s)
                }
            }

            Stepper(value: Binding(
                get: { viewModel.preferences.commuteMinutes },
                set: { newValue in
                    viewModel.preferences.commuteMinutes = newValue
                    viewModel.savePreferences()
                }
            ), in: 0...120, step: 5) {
                HStack {
                    Text("Commute")
                    Spacer()
                    Text("\(viewModel.preferences.commuteMinutes) min")
                        .foregroundStyle(Color.secondary)
                }
            }

            Stepper(value: Binding(
                get: { viewModel.preferences.windDownMinutes },
                set: { newValue in
                    viewModel.preferences.windDownMinutes = newValue
                    viewModel.savePreferences()
                }
            ), in: 5...60, step: 5) {
                HStack {
                    Text("Wind-Down")
                    Spacer()
                    Text("\(viewModel.preferences.windDownMinutes) min")
                        .foregroundStyle(Color.secondary)
                }
            }

            Stepper(value: Binding(
                get: { viewModel.preferences.wakeBufferMinutes },
                set: { newValue in
                    viewModel.preferences.wakeBufferMinutes = newValue
                    viewModel.savePreferences()
                }
            ), in: 0...60, step: 5) {
                HStack {
                    Text("Wake Buffer")
                    Spacer()
                    Text("\(viewModel.preferences.wakeBufferMinutes) min")
                        .foregroundStyle(Color.secondary)
                }
            }
        } header: {
            Text("Schedule Preferences")
        }
    }

    private var healthSection: some View {
        Section {
            HStack {
                Image(systemName: "heart.circle.fill")
                    .foregroundStyle(.red)
                    .font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text("HealthKit Integration")
                        .font(.headline)
                    Text("Sync sleep data to Apple Health via HealthKit")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    showingHealthKitInfo = true
                } label: {
                    Text("Learn More")
                        .font(.caption)
                        .foregroundStyle(Color.moonlightGold)
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 2)

            Toggle(isOn: Binding(
                get: { viewModel.preferences.healthKitEnabled },
                set: { newValue in viewModel.toggleHealthKit(newValue) }
            )) {
                Text("Sync Sleep to HealthKit")
            }

            Toggle(isOn: Binding(
                get: { viewModel.preferences.notificationsEnabled },
                set: { newValue in viewModel.toggleNotifications(newValue) }
            )) {
                Text("Smart Notifications")
            }
        } header: {
            HStack {
                Text("Apple Health (HealthKit)")
                Spacer()
                Image(systemName: "heart.text.square.fill")
                    .foregroundStyle(.red)
            }
        } footer: {
            Text("This app uses the HealthKit framework to read your sleep data from Apple Health and write planned sleep windows back. This requires your explicit permission. Health data never leaves your device.")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    private var notificationsSection: some View {
        Section {
            Toggle(isOn: Binding(
                get: { viewModel.preferences.notificationsEnabled },
                set: { newValue in viewModel.toggleNotifications(newValue) }
            )) {
                Text("Bedtime & Wake Reminders")
            }
        } header: {
            Text("Notifications")
        } footer: {
            Text("Receive wind-down, bedtime, wake, caffeine cutoff, and light guidance reminders.")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    private var supportSection: some View {
        Section {
            Button {
                showingContactSupport = true
            } label: {
                HStack {
                    Image(systemName: "envelope.fill")
                        .foregroundStyle(Color.moonlightGold)
                    Text("Contact Support")
                        .foregroundStyle(Color.white)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(Color.secondary)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Contact support")

            Link(destination: URL(string: "https://\(githubUser).github.io/\(appName)/support.html")!) {
                HStack {
                    Image(systemName: "questionmark.circle.fill")
                        .foregroundStyle(Color.moonlightGold)
                    Text("Support Page")
                        .foregroundStyle(Color.white)
                    Spacer()
                    Image(systemName: "arrow.up.right.square")
                        .foregroundStyle(Color.secondary)
                }
            }
            .accessibilityLabel("Open support page")
        } header: {
            Text("Support")
        }
    }

    private var legalSection: some View {
        Section {
            Link(destination: URL(string: "https://\(githubUser).github.io/\(appName)/privacy.html")!) {
                HStack {
                    Text("Privacy Policy")
                        .foregroundStyle(Color.white)
                    Spacer()
                    Image(systemName: "arrow.up.right.square")
                        .foregroundStyle(Color.secondary)
                }
            }

            Link(destination: URL(string: "https://\(githubUser).github.io/\(appName)/terms.html")!) {
                HStack {
                    Text("Terms of Use")
                        .foregroundStyle(Color.white)
                    Spacer()
                    Image(systemName: "arrow.up.right.square")
                        .foregroundStyle(Color.secondary)
                }
            }
        } header: {
            Text("Legal")
        }
    }

    private var aboutSection: some View {
        Section {
            HStack {
                Text(appVersion)
                    .foregroundStyle(Color.secondary)
                Spacer()
            }
        } header: {
            Text("About")
        }
    }
}

struct HealthKitInfoView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Image(systemName: "heart.text.square.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.red)

                    Text("HealthKit Integration")
                        .font(.title.bold())

                    VStack(alignment: .leading, spacing: 16) {
                        InfoRow(icon: "bed.double.fill", title: "Sleep Data Read",
                            desc: "MoonShift reads your sleep analysis from Apple Health (recorded by Apple Watch or iPhone) to calculate your recovery score and sleep debt.")

                        InfoRow(icon: "heart.fill", title: "Heart Rate & HRV",
                            desc: "Optional heart rate variability data helps refine your recovery score.")

                        InfoRow(icon: "arrow.down.circle.fill", title: "Sleep Plans Written",
                            desc: "Your planned sleep windows can be written back to Apple Health so they appear alongside your actual sleep data.")

                        InfoRow(icon: "lock.fill", title: "Privacy First",
                            desc: "All health data stays on your device. Nothing is uploaded to any server. HealthKit access requires your explicit permission.")
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
            .background(Color.nightIndigoDeep.ignoresSafeArea())
            .navigationTitle("HealthKit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.moonlightGold)
                }
            }
        }
    }
}

struct InfoRow: View {
    let icon: String
    let title: String
    let desc: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color.moonlightGold)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color.white)
                Text(desc)
                    .font(.subheadline)
                    .foregroundStyle(Color.secondary)
            }
        }
    }
}
