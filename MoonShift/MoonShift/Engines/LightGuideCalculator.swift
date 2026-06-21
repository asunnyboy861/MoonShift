import Foundation

struct LightGuideCalculator {
    static func generateLightGuidance(for shift: Shift?, sleepWindow: SleepEngine.SleepWindow, nextShift: Shift?) -> [LightEvent] {
        SleepEngine.calculateLightGuidance(for: shift, sleepWindow: sleepWindow, nextShift: nextShift)
    }

    static func lightActionIcon(_ action: LightAction) -> String {
        switch action {
        case .seek: return "sun.max.fill"
        case .avoid: return "moon.fill"
        }
    }

    static func lightActionColor(_ action: LightAction) -> String {
        switch action {
        case .seek: return "#FFD700"
        case .avoid: return "#4A4E69"
        }
    }

    static func lightActionLabel(_ action: LightAction) -> String {
        switch action {
        case .seek: return "Seek Light"
        case .avoid: return "Avoid Light"
        }
    }
}
