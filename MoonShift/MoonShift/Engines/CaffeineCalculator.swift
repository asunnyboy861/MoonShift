import Foundation

struct CaffeineCalculator {
    static let halfLifeHours: Double = 6

    static func calculateCurrentCaffeineLevel(logs: [CaffeineLog], at time: Date = Date()) -> Double {
        logs.reduce(0.0) { total, log in
            let hoursSince = time.timeIntervalSince(log.timestamp) / 3600
            if hoursSince < 0 { return total }
            let decayFactor = pow(0.5, hoursSince / halfLifeHours)
            return total + Double(log.amountMg) * decayFactor
        }
    }

    static func calculateTodayIntake(logs: [CaffeineLog], on date: Date = Date()) -> Int {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? date
        return logs
            .filter { $0.timestamp >= dayStart && $0.timestamp < dayEnd }
            .reduce(0) { $0 + $1.amountMg }
    }

    static func isCaffeineSafe(currentLevel: Double, cutoff: Date, now: Date = Date()) -> Bool {
        now < cutoff
    }

    static func timeUntilCutoff(cutoff: Date, now: Date = Date()) -> TimeInterval {
        max(0, cutoff.timeIntervalSince(now))
    }

    static func formatCaffeineLevel(_ mg: Double) -> String {
        if mg < 1 { return "0 mg" }
        return "\(Int(mg.rounded())) mg"
    }

    static func formatTimeUntil(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
}
