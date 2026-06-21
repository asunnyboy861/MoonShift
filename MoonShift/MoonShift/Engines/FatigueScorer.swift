import Foundation

struct FatigueScorer {
    static func calculateFatigueScore(
        sleepLogs: [SleepLog],
        caffeineLogs: [CaffeineLog],
        currentShift: Shift?,
        sleepWindow: SleepEngine.SleepWindow,
        prefs: UserPreferences
    ) -> FatiguePrediction {
        let calendar = Calendar.current
        let now = Date()
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        let recentLogs = sleepLogs.filter { $0.startTime >= sevenDaysAgo }

        let durationScore = calculateDurationScore(logs: recentLogs, targetHours: prefs.targetSleepHours)
        let timingScore = calculateTimingScore(logs: recentLogs, shift: currentShift, sleepWindow: sleepWindow)
        let consistencyScore = calculateConsistencyScore(logs: recentLogs)
        let caffeineScore = calculateCaffeineScore(logs: caffeineLogs, sleepWindow: sleepWindow)
        let circadianScore = 100 - (currentShift?.shiftType.circadianDisruption ?? 0)

        let weighted = Int(
            Double(durationScore) * 0.35 +
            Double(timingScore) * 0.25 +
            Double(consistencyScore) * 0.20 +
            Double(caffeineScore) * 0.10 +
            Double(circadianScore) * 0.10
        )

        let clampedScore = max(0, min(100, weighted))
        let recommendation = recommendation(for: clampedScore, shift: currentShift)

        return FatiguePrediction(
            score: clampedScore,
            durationScore: durationScore,
            timingScore: timingScore,
            consistencyScore: consistencyScore,
            caffeineScore: caffeineScore,
            circadianScore: circadianScore,
            recommendation: recommendation
        )
    }

    private static func calculateDurationScore(logs: [SleepLog], targetHours: Double) -> Int {
        guard !logs.isEmpty else { return 50 }
        let avgHours = logs.reduce(0.0) { $0 + $1.durationHours } / Double(logs.count)
        let ratio = avgHours / targetHours
        return Int(max(0, min(100, ratio * 100)))
    }

    private static func calculateTimingScore(logs: [SleepLog], shift: Shift?, sleepWindow: SleepEngine.SleepWindow) -> Int {
        guard !logs.isEmpty else { return 50 }
        let targetStart = sleepWindow.start
        var totalScore = 0
        for log in logs {
            let diff = abs(log.startTime.timeIntervalSince(targetStart))
            let hoursOff = diff / 3600
            let score = max(0, 100 - Int(hoursOff * 10))
            totalScore += score
        }
        return totalScore / logs.count
    }

    private static func calculateConsistencyScore(logs: [SleepLog]) -> Int {
        guard logs.count >= 2 else { return 70 }
        let startTimes = logs.map { $0.startTime.timeIntervalSinceReferenceDate }
        let mean = startTimes.reduce(0, +) / Double(startTimes.count)
        let variance = startTimes.reduce(0.0) { $0 + pow($1 - mean, 2) } / Double(startTimes.count)
        let stdDevHours = sqrt(variance) / 3600
        return Int(max(0, min(100, 100 - Int(stdDevHours * 15))))
    }

    private static func calculateCaffeineScore(logs: [CaffeineLog], sleepWindow: SleepEngine.SleepWindow) -> Int {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: Date())
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? Date()
        let todayCaffeine = logs
            .filter { $0.timestamp >= dayStart && $0.timestamp < dayEnd }
            .reduce(0) { $0 + $1.amountMg }

        let cutoffStart = sleepWindow.start.addingTimeInterval(-6 * 3600)
        let nearBedtimeCaffeine = logs
            .filter { $0.timestamp >= cutoffStart && $0.timestamp < sleepWindow.start }
            .reduce(0) { $0 + $1.amountMg }

        let baseScore = max(0, 100 - (todayCaffeine / 3))
        let penalty = min(50, nearBedtimeCaffeine / 2)
        return max(0, baseScore - penalty)
    }

    private static func recommendation(for score: Int, shift: Shift?) -> String {
        if score >= 70 {
            return "You're recovering well. Maintain your current routine."
        } else if score >= 40 {
            return "Moderate fatigue detected. Prioritize your sleep window tonight."
        } else {
            if shift?.shiftType == .night {
                return "High fatigue. Consider a 20-min power nap before your shift and avoid caffeine after midnight."
            }
            return "You need recovery. Protect your sleep window and limit caffeine today."
        }
    }
}
