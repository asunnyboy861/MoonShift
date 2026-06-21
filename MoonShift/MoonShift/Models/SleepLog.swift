import Foundation
import SwiftData

enum SleepSource: String, Codable {
    case manual
    case healthKit
    case planned
}

enum SleepQuality: String, Codable, CaseIterable, Identifiable {
    case good
    case okay
    case poor

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .good: return "😊"
        case .okay: return "😐"
        case .poor: return "😞"
        }
    }

    var displayName: String {
        switch self {
        case .good: return "Good"
        case .okay: return "Okay"
        case .poor: return "Poor"
        }
    }

    var score: Int {
        switch self {
        case .good: return 100
        case .okay: return 60
        case .poor: return 25
        }
    }
}

@Model
final class SleepLog {
    @Attribute(.unique) var id: UUID
    var startTime: Date
    var endTime: Date
    var date: Date
    var sourceRaw: String
    var qualityRaw: String?
    var durationMinutes: Int
    var createdAt: Date

    var source: SleepSource {
        get { SleepSource(rawValue: sourceRaw) ?? .manual }
        set { sourceRaw = newValue.rawValue }
    }

    var quality: SleepQuality? {
        get { qualityRaw.flatMap { SleepQuality(rawValue: $0) } }
        set { qualityRaw = newValue?.rawValue }
    }

    init(
        id: UUID = UUID(),
        startTime: Date,
        endTime: Date,
        source: SleepSource = .manual,
        quality: SleepQuality? = nil
    ) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.date = Calendar.current.startOfDay(for: startTime)
        self.sourceRaw = source.rawValue
        self.qualityRaw = quality?.rawValue
        self.durationMinutes = max(0, Int(endTime.timeIntervalSince(startTime) / 60))
        self.createdAt = Date()
    }

    var durationHours: Double {
        Double(durationMinutes) / 60.0
    }
}
