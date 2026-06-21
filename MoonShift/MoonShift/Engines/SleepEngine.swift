import Foundation

struct SleepPlanResult {
    let date: Date
    let shiftId: UUID?
    let sleepStart: Date
    let sleepEnd: Date
    let naps: [NapPlan]
    let lightGuidance: [LightEvent]
    let caffeineCutoff: Date
    let transitionPlan: TransitionPlan?
    let fatiguePrediction: FatiguePrediction
}

struct ShiftContext {
    let currentShift: Shift?
    let previousShift: Shift?
    let nextShift: Shift?
    let sleepLogs: [SleepLog]
    let caffeineLogs: [CaffeineLog]
    let preferences: UserPreferences
}

struct SleepEngine {
    static func generateSleepPlan(for date: Date, context: ShiftContext) -> SleepPlanResult {
        let calendar = Calendar.current
        let prefs = context.preferences
        let shift = context.currentShift

        let sleepWindow = calculateMainSleepWindow(for: date, shift: shift, nextShift: context.nextShift, prefs: prefs)
        let naps = calculateOptimalNaps(for: date, shift: shift, sleepWindow: sleepWindow, sleepLogs: context.sleepLogs, prefs: prefs)
        let lightGuidance = calculateLightGuidance(for: shift, sleepWindow: sleepWindow, nextShift: context.nextShift)
        let caffeineCutoff = calculateCaffeineCutoff(sleepStart: sleepWindow.start, prefs: prefs)
        let transitionPlan = calculateTransitionPlan(currentShift: shift, previousShift: context.previousShift, nextShift: context.nextShift, date: date, prefs: prefs)
        let fatiguePrediction = FatigueScorer.calculateFatigueScore(
            sleepLogs: context.sleepLogs,
            caffeineLogs: context.caffeineLogs,
            currentShift: shift,
            sleepWindow: sleepWindow,
            prefs: prefs
        )

        return SleepPlanResult(
            date: date,
            shiftId: shift?.id,
            sleepStart: sleepWindow.start,
            sleepEnd: sleepWindow.end,
            naps: naps,
            lightGuidance: lightGuidance,
            caffeineCutoff: caffeineCutoff,
            transitionPlan: transitionPlan,
            fatiguePrediction: fatiguePrediction
        )
    }

    struct SleepWindow {
        let start: Date
        let end: Date
    }

    static func calculateMainSleepWindow(for date: Date, shift: Shift?, nextShift: Shift?, prefs: UserPreferences) -> SleepWindow {
        guard let shift = shift, shift.shiftType != .off else {
            let calendar = Calendar.current
            let dayStart = calendar.startOfDay(for: date)
            let sleepStart = dayStart.addingTimeInterval(22 * 3600)
            let sleepEnd = sleepStart.addingTimeInterval(prefs.targetSleepHours * 3600)
            return SleepWindow(start: sleepStart, end: sleepEnd)
        }

        let commute = TimeInterval(prefs.commuteMinutes * 60)
        let windDown = TimeInterval(prefs.windDownMinutes * 60)
        let wakeBuffer = TimeInterval(prefs.wakeBufferMinutes * 60)
        let targetSeconds = prefs.targetSleepHours * 3600

        switch shift.shiftType {
        case .night:
            let sleepStart = shift.endTime.addingTimeInterval(commute + windDown)
            var sleepEnd = sleepStart.addingTimeInterval(targetSeconds)
            if let next = nextShift, next.shiftType != .off {
                let maxEnd = next.startTime.addingTimeInterval(-commute - wakeBuffer)
                if sleepEnd > maxEnd {
                    sleepEnd = maxEnd
                }
            }
            return SleepWindow(start: sleepStart, end: sleepEnd)

        case .day:
            let sleepEnd = shift.startTime.addingTimeInterval(-commute - wakeBuffer)
            let sleepStart = sleepEnd.addingTimeInterval(-targetSeconds)
            return SleepWindow(start: sleepStart, end: sleepEnd)

        case .evening:
            let sleepStart = shift.endTime.addingTimeInterval(commute + windDown)
            var sleepEnd = sleepStart.addingTimeInterval(targetSeconds)
            if let next = nextShift, next.shiftType != .off {
                let maxEnd = next.startTime.addingTimeInterval(-commute - wakeBuffer)
                if sleepEnd > maxEnd {
                    sleepEnd = maxEnd
                }
            }
            return SleepWindow(start: sleepStart, end: sleepEnd)

        case .custom, .off:
            let sleepStart = shift.endTime.addingTimeInterval(commute + windDown)
            let sleepEnd = sleepStart.addingTimeInterval(targetSeconds)
            return SleepWindow(start: sleepStart, end: sleepEnd)
        }
    }

    static func calculateOptimalNaps(for date: Date, shift: Shift?, sleepWindow: SleepWindow, sleepLogs: [SleepLog], prefs: UserPreferences) -> [NapPlan] {
        let sleepDebtHours = calculateSleepDebt(sleepLogs: sleepLogs, targetHours: prefs.targetSleepHours)
        var naps: [NapPlan] = []

        if sleepDebtHours > 4 {
            let napStart = sleepWindow.start.addingTimeInterval(-3 * 3600)
            let napEnd = napStart.addingTimeInterval(90 * 60)
            naps.append(NapPlan(startTime: napStart, endTime: napEnd, reason: "Sleep debt is \(Int(sleepDebtHours))h — take a full 90-min cycle nap to restore.", napType: "Cycle Nap"))
        } else if sleepDebtHours > 2 {
            let napStart = sleepWindow.start.addingTimeInterval(-2 * 3600)
            let napEnd = napStart.addingTimeInterval(20 * 60)
            naps.append(NapPlan(startTime: napStart, endTime: napEnd, reason: "Sleep debt is \(Int(sleepDebtHours))h — a 20-min power nap will boost alertness.", napType: "Power Nap"))
        }

        if shift?.shiftType == .night {
            let preShiftNapStart = shift!.startTime.addingTimeInterval(-30 * 60)
            let preShiftNapEnd = shift!.startTime.addingTimeInterval(-10 * 60)
            naps.append(NapPlan(startTime: preShiftNapStart, endTime: preShiftNapEnd, reason: "Pre-shift nap to boost alertness for the night ahead.", napType: "Pre-Shift Nap"))
        }

        return naps
    }

    static func calculateSleepDebt(sleepLogs: [SleepLog], targetHours: Double) -> Double {
        let calendar = Calendar.current
        let now = Date()
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        let recentLogs = sleepLogs.filter { $0.startTime >= sevenDaysAgo }
        let totalSleepHours = recentLogs.reduce(0.0) { $0 + $1.durationHours }
        let targetTotal = targetHours * 7
        return max(0, targetTotal - totalSleepHours)
    }

    static func calculateLightGuidance(for shift: Shift?, sleepWindow: SleepWindow, nextShift: Shift?) -> [LightEvent] {
        guard let shift = shift, shift.shiftType != .off else { return [] }

        var events: [LightEvent] = []

        switch shift.shiftType {
        case .night:
            events.append(LightEvent(time: shift.endTime, action: .avoid, reason: "Wear sunglasses on your commute home to protect your circadian rhythm.", icon: "eyeglasses"))
            events.append(LightEvent(time: sleepWindow.end, action: .seek, reason: "Get bright light immediately to reset your circadian clock.", icon: "sun.max"))
            if let next = nextShift, next.shiftType != .off {
                let oneHourBefore = next.startTime.addingTimeInterval(-3600)
                events.append(LightEvent(time: oneHourBefore, action: .seek, reason: "Get bright light before your next shift to boost alertness.", icon: "sun.max"))
            }
        case .day:
            let threeHoursBeforeSleep = sleepWindow.start.addingTimeInterval(-3 * 3600)
            events.append(LightEvent(time: threeHoursBeforeSleep, action: .avoid, reason: "Dim lights to prepare your body for sleep.", icon: "moon"))
            events.append(LightEvent(time: sleepWindow.end, action: .seek, reason: "Get morning sunlight to reinforce your day-shift rhythm.", icon: "sun.max"))
        case .evening:
            let twoHoursBeforeSleep = sleepWindow.start.addingTimeInterval(-2 * 3600)
            events.append(LightEvent(time: twoHoursBeforeSleep, action: .avoid, reason: "Reduce light exposure to wind down.", icon: "moon"))
        case .custom, .off:
            break
        }

        return events
    }

    static func calculateCaffeineCutoff(sleepStart: Date, prefs: UserPreferences) -> Date {
        sleepStart.addingTimeInterval(-prefs.caffeineSensitivity.cutoffHours * 3600)
    }

    static func calculateTransitionPlan(currentShift: Shift?, previousShift: Shift?, nextShift: Shift?, date: Date, prefs: UserPreferences) -> TransitionPlan? {
        guard let current = currentShift, let next = nextShift else { return nil }
        if current.shiftType == next.shiftType { return nil }
        if next.shiftType == .off { return nil }

        let commute = TimeInterval(prefs.commuteMinutes * 60)
        let windDown = TimeInterval(prefs.windDownMinutes * 60)

        let phase1Start = current.endTime.addingTimeInterval(commute + windDown)
        let phase1End = phase1Start.addingTimeInterval(4 * 3600)

        let calendar = Calendar.current
        let nextDay = calendar.date(byAdding: .day, value: 1, to: date) ?? date
        let phase2Start = calendar.date(bySettingHour: 22, minute: 0, second: 0, of: nextDay) ?? nextDay
        let phase2End = phase2Start.addingTimeInterval(7 * 3600)

        return TransitionPlan(
            phases: [
                TransitionPhase(
                    title: "Phase 1 — Short Recovery Sleep",
                    sleepStart: phase1Start,
                    sleepEnd: phase1End,
                    lightStrategy: "Avoid bright light after this short sleep to stay sleepy for tonight.",
                    caffeineStrategy: "No caffeine after waking from this nap."
                ),
                TransitionPhase(
                    title: "Phase 2 — Full Night Sleep",
                    sleepStart: phase2Start,
                    sleepEnd: phase2End,
                    lightStrategy: "Get bright light on waking to lock in the new schedule.",
                    caffeineStrategy: "Resume normal caffeine intake in the morning."
                )
            ],
            summary: "Transitioning from \(current.shiftType.displayName) to \(next.shiftType.displayName). Split sleep helps your body adjust."
        )
    }
}

extension Date {
    func addingCalendarDays(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
}
