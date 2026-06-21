import Foundation
import SwiftData

enum LightAction: String, Codable {
    case seek
    case avoid
}

struct LightEvent: Codable, Identifiable, Hashable {
    var id: UUID
    var time: Date
    var action: LightAction
    var reason: String
    var icon: String

    init(id: UUID = UUID(), time: Date, action: LightAction, reason: String, icon: String) {
        self.id = id
        self.time = time
        self.action = action
        self.reason = reason
        self.icon = icon
    }
}

struct NapPlan: Codable, Identifiable, Hashable {
    var id: UUID
    var startTime: Date
    var endTime: Date
    var durationMinutes: Int
    var reason: String
    var napType: String

    init(id: UUID = UUID(), startTime: Date, endTime: Date, reason: String, napType: String) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.durationMinutes = max(0, Int(endTime.timeIntervalSince(startTime) / 60))
        self.reason = reason
        self.napType = napType
    }
}

struct TransitionPhase: Codable, Identifiable, Hashable {
    var id: UUID
    var title: String
    var sleepStart: Date
    var sleepEnd: Date
    var lightStrategy: String
    var caffeineStrategy: String

    init(id: UUID = UUID(), title: String, sleepStart: Date, sleepEnd: Date, lightStrategy: String, caffeineStrategy: String) {
        self.id = id
        self.title = title
        self.sleepStart = sleepStart
        self.sleepEnd = sleepEnd
        self.lightStrategy = lightStrategy
        self.caffeineStrategy = caffeineStrategy
    }
}

struct TransitionPlan: Codable, Hashable {
    var phases: [TransitionPhase]
    var summary: String
}

struct FatiguePrediction: Codable, Hashable {
    var score: Int
    var durationScore: Int
    var timingScore: Int
    var consistencyScore: Int
    var caffeineScore: Int
    var circadianScore: Int
    var recommendation: String
}

@Model
final class SleepPlan {
    @Attribute(.unique) var id: UUID
    var date: Date
    var shiftId: UUID?
    var sleepStart: Date
    var sleepEnd: Date
    var sleepDurationMinutes: Int
    var napsData: Data
    var lightGuidanceData: Data
    var caffeineCutoff: Date
    var transitionPlanData: Data?
    var fatiguePredictionData: Data
    var createdAt: Date

    init(
        id: UUID = UUID(),
        date: Date,
        shiftId: UUID? = nil,
        sleepStart: Date,
        sleepEnd: Date,
        naps: [NapPlan] = [],
        lightGuidance: [LightEvent] = [],
        caffeineCutoff: Date,
        transitionPlan: TransitionPlan? = nil,
        fatiguePrediction: FatiguePrediction
    ) {
        self.id = id
        self.date = date
        self.shiftId = shiftId
        self.sleepStart = sleepStart
        self.sleepEnd = sleepEnd
        self.sleepDurationMinutes = max(0, Int(sleepEnd.timeIntervalSince(sleepStart) / 60))
        self.napsData = (try? JSONEncoder().encode(naps)) ?? Data()
        self.lightGuidanceData = (try? JSONEncoder().encode(lightGuidance)) ?? Data()
        self.caffeineCutoff = caffeineCutoff
        self.transitionPlanData = transitionPlan.flatMap { try? JSONEncoder().encode($0) }
        self.fatiguePredictionData = (try? JSONEncoder().encode(fatiguePrediction)) ?? Data()
        self.createdAt = Date()
    }

    var naps: [NapPlan] {
        (try? JSONDecoder().decode([NapPlan].self, from: napsData)) ?? []
    }

    var lightGuidance: [LightEvent] {
        (try? JSONDecoder().decode([LightEvent].self, from: lightGuidanceData)) ?? []
    }

    var transitionPlan: TransitionPlan? {
        guard let data = transitionPlanData else { return nil }
        return try? JSONDecoder().decode(TransitionPlan.self, from: data)
    }

    var fatiguePrediction: FatiguePrediction {
        (try? JSONDecoder().decode(FatiguePrediction.self, from: fatiguePredictionData)) ?? FatiguePrediction(score: 50, durationScore: 50, timingScore: 50, consistencyScore: 50, caffeineScore: 50, circadianScore: 50, recommendation: "Maintain your sleep schedule.")
    }
}
