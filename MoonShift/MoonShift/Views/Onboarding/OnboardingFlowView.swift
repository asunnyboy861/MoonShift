import SwiftUI
import SwiftData

struct OnboardingFlowView: View {
    let onCompleted: () -> Void
    @State private var currentPage = 0

    var body: some View {
        TabView(selection: $currentPage) {
            WelcomeView(onGetStarted: { currentPage = 1 })
                .tag(0)

            ShiftSetupView(onContinue: { currentPage = 2 })
                .tag(1)

            CommuteSetupView(onContinue: { currentPage = 3 })
                .tag(2)

            HealthKitSetupView(onCompleted: onCompleted)
                .tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .background(Color.nightIndigoDeep.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}

struct WelcomeView: View {
    let onGetStarted: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "moon.stars.fill")
                .font(.system(size: 80))
                .foregroundStyle(Color.moonlightGold)
                .accessibilityLabel("MoonShift logo")

            VStack(spacing: 12) {
                Text("MoonShift")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color.white)

                Text("Sleep & Recovery for Shift Work")
                    .font(.title3)
                    .foregroundStyle(Color.moonlightGold)

                Text("Built for nurses, first responders, pilots, and everyone working non-traditional hours.")
                    .font(.body)
                    .foregroundStyle(Color.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()

            Button(action: onGetStarted) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundStyle(Color.nightIndigo)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.moonlightGold)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 32)
            .accessibilityLabel("Get Started button")

            Text("Takes 30 seconds. No account needed.")
                .font(.caption)
                .foregroundStyle(Color.secondary)

            Spacer()
        }
        .padding(.bottom, 60)
    }
}

struct ShiftSetupView: View {
    let onContinue: () -> Void
    @EnvironmentObject private var dataContext: SwiftDataContext
    @State private var selectedType: ShiftType?

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            VStack(spacing: 8) {
                Text("What shift do you work?")
                    .font(.title.bold())
                    .foregroundStyle(Color.white)
                Text("We'll build your sleep plan around this.")
                    .font(.subheadline)
                    .foregroundStyle(Color.secondary)
            }

            VStack(spacing: 12) {
                ForEach([ShiftType.day, .evening, .night, .custom]) { type in
                    Button {
                        selectedType = type
                    } label: {
                        HStack {
                            Image(systemName: type.icon)
                                .font(.title2)
                                .foregroundStyle(Color.moonlightGold)
                                .frame(width: 32)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(type.displayName)
                                    .font(.headline)
                                    .foregroundStyle(Color.white)
                                Text(shiftDescription(type))
                                    .font(.caption)
                                    .foregroundStyle(Color.secondary)
                            }

                            Spacer()

                            if selectedType == type {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.moonlightGold)
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedType == type ? Color.moonlightGold.opacity(0.15) : Color.white.opacity(0.05))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(selectedType == type ? Color.moonlightGold : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(type.displayName) shift")
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            Button {
                saveShiftType()
            } label: {
                Text("Continue")
                    .font(.headline)
                    .foregroundStyle(Color.nightIndigo)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(selectedType != nil ? Color.moonlightGold : Color.gray.opacity(0.3))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .disabled(selectedType == nil)
            .padding(.horizontal, 32)
        }
        .padding(.bottom, 60)
    }

    private func shiftDescription(_ type: ShiftType) -> String {
        switch type {
        case .day: return "6:00 AM – 6:00 PM"
        case .evening: return "2:00 PM – 10:00 PM"
        case .night: return "6:00 PM – 6:00 AM"
        case .custom: return "Set your own hours"
        case .off: return ""
        }
    }

    private func saveShiftType() {
        guard let type = selectedType else { return }
        let prefs = dataContext.fetchUserPreferences()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let startTime: Date
        let endTime: Date

        switch type {
        case .day:
            startTime = calendar.date(bySettingHour: 6, minute: 0, second: 0, of: today) ?? today
            endTime = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: today) ?? today
        case .evening:
            startTime = calendar.date(bySettingHour: 14, minute: 0, second: 0, of: today) ?? today
            endTime = calendar.date(bySettingHour: 22, minute: 0, second: 0, of: today) ?? today
        case .night:
            startTime = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: today) ?? today
            endTime = calendar.date(bySettingHour: 6, minute: 0, second: 0, of: today.addingCalendarDays(1)) ?? today
        case .custom, .off:
            startTime = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: today) ?? today
            endTime = calendar.date(bySettingHour: 17, minute: 0, second: 0, of: today) ?? today
        }

        let shift = Shift(shiftType: type, startTime: startTime, endTime: endTime, date: today)
        dataContext.context.insert(shift)
        dataContext.save()

        onContinue()
    }
}

struct CommuteSetupView: View {
    let onContinue: () -> Void
    @EnvironmentObject private var dataContext: SwiftDataContext
    @State private var commuteMinutes: Int = 30

    let options = [15, 30, 45, 60]

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            VStack(spacing: 8) {
                Text("How long is your commute?")
                    .font(.title.bold())
                    .foregroundStyle(Color.white)
                Text("Used to time your sleep window and reminders.")
                    .font(.subheadline)
                    .foregroundStyle(Color.secondary)
            }

            HStack(spacing: 12) {
                ForEach(options, id: \.self) { minutes in
                    Button {
                        commuteMinutes = minutes
                    } label: {
                        VStack(spacing: 4) {
                            Text("\(minutes)")
                                .font(.title.bold())
                            Text("min")
                                .font(.caption)
                        }
                        .foregroundStyle(commuteMinutes == minutes ? Color.nightIndigo : Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(commuteMinutes == minutes ? Color.moonlightGold : Color.white.opacity(0.05))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(commuteMinutes == minutes ? Color.moonlightGold : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(minutes) minutes commute")
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            Button {
                let prefs = dataContext.fetchUserPreferences()
                prefs.commuteMinutes = commuteMinutes
                dataContext.save()
                onContinue()
            } label: {
                Text("Continue")
                    .font(.headline)
                    .foregroundStyle(Color.nightIndigo)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.moonlightGold)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 32)
        }
        .padding(.bottom, 60)
    }
}

struct HealthKitSetupView: View {
    let onCompleted: () -> Void
    @EnvironmentObject private var dataContext: SwiftDataContext
    @EnvironmentObject private var healthKitManager: HealthKitManager

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "heart.text.square.fill")
                .font(.system(size: 70))
                .foregroundStyle(Color.red)
                .accessibilityLabel("Apple Health icon")

            VStack(spacing: 8) {
                Text("Connect Apple Health")
                    .font(.title.bold())
                    .foregroundStyle(Color.white)
                Text("Sync sleep data from your Apple Watch for accurate recovery scores.")
                    .font(.subheadline)
                    .foregroundStyle(Color.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()

            VStack(spacing: 12) {
                Button {
                    Task {
                        let success = await healthKitManager.requestAuthorization()
                        let prefs = dataContext.fetchUserPreferences()
                        prefs.healthKitEnabled = success
                        prefs.hasCompletedOnboarding = true
                        dataContext.save()
                        onCompleted()
                    }
                } label: {
                    Text("Connect Apple Health")
                        .font(.headline)
                        .foregroundStyle(Color.nightIndigo)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.moonlightGold)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .accessibilityLabel("Connect Apple Health button")

                Button {
                    let prefs = dataContext.fetchUserPreferences()
                    prefs.healthKitEnabled = false
                    prefs.hasCompletedOnboarding = true
                    dataContext.save()
                    onCompleted()
                } label: {
                    Text("Skip for now")
                        .font(.subheadline)
                        .foregroundStyle(Color.secondary)
                }
                .accessibilityLabel("Skip Apple Health setup")
            }
            .padding(.horizontal, 32)

            Spacer()
        }
        .padding(.bottom, 60)
    }
}
