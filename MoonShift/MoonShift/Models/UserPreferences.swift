import Foundation
import SwiftData

enum Chronotype: String, Codable, CaseIterable, Identifiable {
    case morning
    case intermediate
    case evening

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .morning: return "Morning Lark"
        case .intermediate: return "Intermediate"
        case .evening: return "Night Owl"
        }
    }
}

enum CaffeineSensitivity: String, Codable, CaseIterable, Identifiable {
    case low
    case medium
    case high

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }

    var cutoffHours: Double {
        switch self {
        case .low: return 6
        case .medium: return 8
        case .high: return 10
        }
    }
}

@Model
final class UserPreferences {
    @Attribute(.unique) var id: UUID
    var chronotypeRaw: String
    var targetSleepHours: Double
    var commuteMinutes: Int
    var caffeineSensitivityRaw: String
    var windDownMinutes: Int
    var wakeBufferMinutes: Int
    var healthKitEnabled: Bool
    var notificationsEnabled: Bool
    var soundscapeEnabled: Bool
    var darkModeEnabled: Bool
    var hasCompletedOnboarding: Bool
    var isPro: Bool
    var dailyCaffeineLimitMg: Int
    var createdAt: Date
    var updatedAt: Date

    var chronotype: Chronotype {
        get { Chronotype(rawValue: chronotypeRaw) ?? .intermediate }
        set { chronotypeRaw = newValue.rawValue }
    }

    var caffeineSensitivity: CaffeineSensitivity {
        get { CaffeineSensitivity(rawValue: caffeineSensitivityRaw) ?? .medium }
        set { caffeineSensitivityRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        chronotype: Chronotype = .intermediate,
        targetSleepHours: Double = 7.5,
        commuteMinutes: Int = 30,
        caffeineSensitivity: CaffeineSensitivity = .medium,
        windDownMinutes: Int = 15,
        wakeBufferMinutes: Int = 15,
        healthKitEnabled: Bool = false,
        notificationsEnabled: Bool = true,
        soundscapeEnabled: Bool = false,
        darkModeEnabled: Bool = true,
        hasCompletedOnboarding: Bool = false,
        isPro: Bool = false,
        dailyCaffeineLimitMg: Int = 200
    ) {
        self.id = id
        self.chronotypeRaw = chronotype.rawValue
        self.targetSleepHours = targetSleepHours
        self.commuteMinutes = commuteMinutes
        self.caffeineSensitivityRaw = caffeineSensitivity.rawValue
        self.windDownMinutes = windDownMinutes
        self.wakeBufferMinutes = wakeBufferMinutes
        self.healthKitEnabled = healthKitEnabled
        self.notificationsEnabled = notificationsEnabled
        self.soundscapeEnabled = soundscapeEnabled
        self.darkModeEnabled = darkModeEnabled
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.isPro = isPro
        self.dailyCaffeineLimitMg = dailyCaffeineLimitMg
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    static func defaultPreferences() -> UserPreferences {
        UserPreferences()
    }
}
