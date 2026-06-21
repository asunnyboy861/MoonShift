import Foundation
import UserNotifications
import SwiftData
import Combine

@MainActor
final class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    @Published var isAuthorized = false

    private init() {
        Task { await checkAuthorization() }
    }

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            await MainActor.run {
                self.isAuthorized = granted
            }
            return granted
        } catch {
            return false
        }
    }

    private func checkAuthorization() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        await MainActor.run {
            self.isAuthorized = settings.authorizationStatus == .authorized
        }
    }

    func scheduleNotifications(for plan: SleepPlanResult, prefs: UserPreferences) async {
        guard prefs.notificationsEnabled else { return }
        await cancelNotifications(for: plan.date)

        let calendar = Calendar.current

        let windDownTime = plan.sleepStart.addingTimeInterval(-TimeInterval(prefs.windDownMinutes * 60))
        await scheduleNotification(
            identifier: "winddown-\(plan.date.timeIntervalSince1970)",
            title: "Wind Down",
            body: "Sleep in \(prefs.windDownMinutes) minutes. Start your wind-down routine.",
            triggerDate: windDownTime
        )

        await scheduleNotification(
            identifier: "bedtime-\(plan.date.timeIntervalSince1970)",
            title: "Bedtime",
            body: "Time to sleep. Your sleep window is now.",
            triggerDate: plan.sleepStart
        )

        await scheduleNotification(
            identifier: "wake-\(plan.date.timeIntervalSince1970)",
            title: "Wake Up",
            body: "Good morning! Time to start your day.",
            triggerDate: plan.sleepEnd
        )

        await scheduleNotification(
            identifier: "caffeine-\(plan.date.timeIntervalSince1970)",
            title: "Caffeine Cutoff",
            body: "Stop caffeine intake now to protect your sleep.",
            triggerDate: plan.caffeineCutoff
        )

        for event in plan.lightGuidance {
            await scheduleNotification(
                identifier: "light-\(event.id.uuidString)",
                title: event.action == .seek ? "Seek Light" : "Avoid Light",
                body: event.reason,
                triggerDate: event.time
            )
        }

        if let shiftId = plan.shiftId {
            await schedulePreShiftNotification(for: shiftId, plan: plan)
        }
    }

    private func schedulePreShiftNotification(for shiftId: UUID, plan: SleepPlanResult) async {
        let descriptor = FetchDescriptor<Shift>(predicate: #Predicate { $0.id == shiftId })
        let context = SwiftDataContext.shared.context
        guard let shift = try? context.fetch(descriptor).first else { return }
        let preShiftTime = shift.startTime.addingTimeInterval(-30 * 60)
        await scheduleNotification(
            identifier: "preshift-\(shift.id.uuidString)",
            title: "Shift Reminder",
            body: "Your \(shift.shiftType.displayName) starts in 30 minutes.",
            triggerDate: preShiftTime
        )
    }

    func cancelNotifications(for date: Date) async {
        let center = UNUserNotificationCenter.current()
        let identifiers = await center.pendingNotificationRequests().map { $0.identifier }
        let datePrefix = "\(date.timeIntervalSince1970)"
        let toCancel = identifiers.filter { $0.contains(datePrefix) || $0.hasPrefix("light-") }
        if !toCancel.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: toCancel)
        }
    }

    private func scheduleNotification(identifier: String, title: String, body: String, triggerDate: Date) async {
        guard triggerDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
        }
    }
}
