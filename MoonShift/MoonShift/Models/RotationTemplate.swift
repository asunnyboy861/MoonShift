import Foundation
import SwiftData

struct RotationCycle: Codable, Identifiable, Hashable {
    var id: UUID
    var shiftTypeRaw: String
    var days: Int

    var shiftType: ShiftType {
        ShiftType(rawValue: shiftTypeRaw) ?? .custom
    }

    init(id: UUID = UUID(), shiftType: ShiftType, days: Int) {
        self.id = id
        self.shiftTypeRaw = shiftType.rawValue
        self.days = days
    }
}

@Model
final class RotationTemplate {
    @Attribute(.unique) var id: UUID
    var name: String
    var cyclesData: Data
    var createdAt: Date

    var cycles: [RotationCycle] {
        (try? JSONDecoder().decode([RotationCycle].self, from: cyclesData)) ?? []
    }

    init(
        id: UUID = UUID(),
        name: String,
        cycles: [RotationCycle]
    ) {
        self.id = id
        self.name = name
        self.cyclesData = (try? JSONEncoder().encode(cycles)) ?? Data()
        self.createdAt = Date()
    }

    var totalDays: Int {
        cycles.reduce(0) { $0 + $1.days }
    }

    static let presets: [RotationTemplate] = [
        RotationTemplate(name: "3 Day → 3 Night → 3 Off", cycles: [
            RotationCycle(shiftType: .day, days: 3),
            RotationCycle(shiftType: .night, days: 3),
            RotationCycle(shiftType: .off, days: 3)
        ]),
        RotationTemplate(name: "2 Day → 2 Night → 2 Off", cycles: [
            RotationCycle(shiftType: .day, days: 2),
            RotationCycle(shiftType: .night, days: 2),
            RotationCycle(shiftType: .off, days: 2)
        ]),
        RotationTemplate(name: "4 Day → 3 Off", cycles: [
            RotationCycle(shiftType: .day, days: 4),
            RotationCycle(shiftType: .off, days: 3)
        ]),
        RotationTemplate(name: "7 Night → 7 Off", cycles: [
            RotationCycle(shiftType: .night, days: 7),
            RotationCycle(shiftType: .off, days: 7)
        ])
    ]
}
