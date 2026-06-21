import Foundation
import SwiftData

enum ShiftType: String, Codable, CaseIterable, Identifiable {
    case day
    case evening
    case night
    case custom
    case off

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .day: return "Day Shift"
        case .evening: return "Evening Shift"
        case .night: return "Night Shift"
        case .custom: return "Custom Shift"
        case .off: return "Day Off"
        }
    }

    var icon: String {
        switch self {
        case .day: return "sun.max.fill"
        case .evening: return "sun.haze.fill"
        case .night: return "moon.stars.fill"
        case .custom: return "calendar"
        case .off: return "beach.umbrella.fill"
        }
    }

    var circadianDisruption: Int {
        switch self {
        case .day: return 10
        case .evening: return 30
        case .night: return 60
        case .custom: return 30
        case .off: return 0
        }
    }
}

@Model
final class Shift {
    @Attribute(.unique) var id: UUID
    var shiftTypeRaw: String
    var startTime: Date
    var endTime: Date
    var date: Date
    var label: String
    var colorHex: String
    var commuteMinutes: Int
    var createdAt: Date

    var shiftType: ShiftType {
        get { ShiftType(rawValue: shiftTypeRaw) ?? .custom }
        set { shiftTypeRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        shiftType: ShiftType,
        startTime: Date,
        endTime: Date,
        date: Date,
        label: String = "",
        colorHex: String = "#7B68EE",
        commuteMinutes: Int = 30
    ) {
        self.id = id
        self.shiftTypeRaw = shiftType.rawValue
        self.startTime = startTime
        self.endTime = endTime
        self.date = date
        self.label = label.isEmpty ? shiftType.displayName : label
        self.colorHex = colorHex
        self.commuteMinutes = commuteMinutes
        self.createdAt = Date()
    }

    var durationHours: Double {
        max(0, endTime.timeIntervalSince(startTime) / 3600)
    }
}
