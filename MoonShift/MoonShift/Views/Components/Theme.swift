import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 122, 104, 238)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    static let moonlightGold = Color(hex: "#F5C842")
    static let sleepPurple = Color(hex: "#7B68EE")
    static let caffeineBrown = Color(hex: "#C4A882")
    static let lightYellow = Color(hex: "#FFD700")
    static let recoveryGood = Color(hex: "#4CAF50")
    static let recoveryMid = Color(hex: "#FF9800")
    static let recoveryLow = Color(hex: "#F44336")
    static let nightIndigo = Color(hex: "#1A1B3A")
    static let nightIndigoDeep = Color(hex: "#0D0E1F")
}

enum RecoveryLevel {
    case good
    case mid
    case low

    static func from(score: Int) -> RecoveryLevel {
        if score >= 70 { return .good }
        if score >= 40 { return .mid }
        return .low
    }

    var color: Color {
        switch self {
        case .good: return .recoveryGood
        case .mid: return .recoveryMid
        case .low: return .recoveryLow
        }
    }

    var label: String {
        switch self {
        case .good: return "Recovering Well"
        case .mid: return "Moderate Fatigue"
        case .low: return "Needs Recovery"
        }
    }
}

struct DateFormatters {
    static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.timeStyle = .short
        return f
    }()

    static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        return f
    }()

    static let shortDayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f
    }()

    static func formatTime(_ date: Date) -> String {
        timeFormatter.string(from: date)
    }

    static func formatDay(_ date: Date) -> String {
        dayFormatter.string(from: date)
    }

    static func formatDuration(minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        if hours > 0 {
            return mins > 0 ? "\(hours)h \(mins)m" : "\(hours)h"
        }
        return "\(mins)m"
    }

    static func formatDuration(hours: Double) -> String {
        let h = Int(hours)
        let m = Int((hours - Double(h)) * 60)
        if h > 0 {
            return m > 0 ? "\(h)h \(m)m" : "\(h)h"
        }
        return "\(m)m"
    }
}
