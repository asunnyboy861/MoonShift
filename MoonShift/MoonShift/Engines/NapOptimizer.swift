import Foundation

struct NapOptimizer {
    static func calculateOptimalNaps(
        for date: Date,
        shift: Shift?,
        sleepWindow: SleepEngine.SleepWindow,
        sleepLogs: [SleepLog],
        prefs: UserPreferences
    ) -> [NapPlan] {
        SleepEngine.calculateOptimalNaps(for: date, shift: shift, sleepWindow: sleepWindow, sleepLogs: sleepLogs, prefs: prefs)
    }

    static func napTypeIcon(_ napType: String) -> String {
        switch napType {
        case "Cycle Nap": return "bed.double.fill"
        case "Power Nap": return "bolt.fill"
        case "Pre-Shift Nap": return "moon.zzz.fill"
        default: return "moon.fill"
        }
    }

    static func formatNapDuration(_ minutes: Int) -> String {
        if minutes >= 60 {
            let hours = minutes / 60
            let mins = minutes % 60
            return mins > 0 ? "\(hours)h \(mins)m" : "\(hours)h"
        }
        return "\(minutes)m"
    }
}
