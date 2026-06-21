import SwiftUI
import SwiftData
import Combine

@MainActor
final class TodayViewModel: ObservableObject {
    @Published var todayPlan: SleepPlan?
    @Published var todayShift: Shift?
    @Published var recoveryScore: Int = 50
    @Published var caffeineLevel: Double = 0
    @Published var todayCaffeineIntake: Int = 0
    @Published var caffeineCutoff: Date = Date()
    @Published var lightGuidance: [LightEvent] = []
    @Published var naps: [NapPlan] = []
    @Published var transitionPlan: TransitionPlan?
    @Published var sleepLogs: [SleepLog] = []
    @Published var caffeineLogs: [CaffeineLog] = []
    @Published var isLoading = false

    private let dataContext = SwiftDataContext.shared

    func loadToday() {
        isLoading = true
        let today = Date()
        let shifts = dataContext.fetchShifts(for: today)
        todayShift = shifts.first

        sleepLogs = dataContext.fetchSleepLogs(days: 7)
        caffeineLogs = dataContext.fetchCaffeineLogs(days: 7)

        let prefs = dataContext.fetchUserPreferences()

        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? today
        let previousShifts = dataContext.fetchShifts(for: yesterday)
        let nextShifts = dataContext.fetchShifts(for: tomorrow)
        let previousShift = previousShifts.first
        let nextShift = nextShifts.first

        let context = ShiftContext(
            currentShift: todayShift,
            previousShift: previousShift,
            nextShift: nextShift,
            sleepLogs: sleepLogs,
            caffeineLogs: caffeineLogs,
            preferences: prefs
        )

        let result = SleepEngine.generateSleepPlan(for: today, context: context)

        sleepPlanFromResult(result)

        todayCaffeineIntake = CaffeineCalculator.calculateTodayIntake(logs: caffeineLogs)
        caffeineLevel = CaffeineCalculator.calculateCurrentCaffeineLevel(logs: caffeineLogs)

        savePlan(result)

        Task {
            await NotificationManager.shared.scheduleNotifications(for: result, prefs: prefs)
        }

        isLoading = false
    }

    private func sleepPlanFromResult(_ result: SleepPlanResult) {
        recoveryScore = result.fatiguePrediction.score
        caffeineCutoff = result.caffeineCutoff
        lightGuidance = result.lightGuidance
        naps = result.naps
        transitionPlan = result.transitionPlan
    }

    private func savePlan(_ result: SleepPlanResult) {
        let existing = dataContext.fetchSleepPlans(for: result.date)
        for plan in existing {
            dataContext.context.delete(plan)
        }

        let plan = SleepPlan(
            date: result.date,
            shiftId: result.shiftId,
            sleepStart: result.sleepStart,
            sleepEnd: result.sleepEnd,
            naps: result.naps,
            lightGuidance: result.lightGuidance,
            caffeineCutoff: result.caffeineCutoff,
            transitionPlan: result.transitionPlan,
            fatiguePrediction: result.fatiguePrediction
        )
        dataContext.context.insert(plan)
        dataContext.save()
        todayPlan = plan
    }

    var caffeineStatusText: String {
        let now = Date()
        if now < caffeineCutoff {
            let timeLeft = CaffeineCalculator.timeUntilCutoff(cutoff: caffeineCutoff, now: now)
            return "Safe — cutoff in \(CaffeineCalculator.formatTimeUntil(timeLeft))"
        } else {
            return "Cut off — protect your sleep"
        }
    }

    var caffeineStatusColor: Color {
        Date() < caffeineCutoff ? .recoveryGood : .recoveryMid
    }

    var nextSleepText: String {
        guard let plan = todayPlan else { return "—" }
        let now = Date()
        if now < plan.sleepStart {
            let interval = plan.sleepStart.timeIntervalSince(now)
            return "Sleep in \(DateFormatters.formatDuration(minutes: Int(interval / 60)))"
        } else if now < plan.sleepEnd {
            let interval = plan.sleepEnd.timeIntervalSince(now)
            return "Wake in \(DateFormatters.formatDuration(minutes: Int(interval / 60)))"
        } else {
            return "Tomorrow's plan ready"
        }
    }
}
