import Foundation
import SwiftData

struct BeveragePreset: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let mg: Int
    let icon: String
}

enum CaffeineBeverage: String, CaseIterable, Identifiable {
    case coffee
    case espresso
    case energyDrink
    case tea
    case cola
    case custom

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .coffee: return "Coffee"
        case .espresso: return "Espresso"
        case .energyDrink: return "Energy Drink"
        case .tea: return "Tea"
        case .cola: return "Cola"
        case .custom: return "Custom"
        }
    }

    var defaultMg: Int {
        switch self {
        case .coffee: return 95
        case .espresso: return 64
        case .energyDrink: return 80
        case .tea: return 47
        case .cola: return 34
        case .custom: return 50
        }
    }

    var icon: String {
        switch self {
        case .coffee: return "cup.and.saucer.fill"
        case .espresso: return "espresso"
        case .energyDrink: return "bolt.fill"
        case .tea: return "leaf.fill"
        case .cola: return "drop.fill"
        case .custom: return "plus.circle"
        }
    }
}

@Model
final class CaffeineLog {
    @Attribute(.unique) var id: UUID
    var beverageName: String
    var amountMg: Int
    var timestamp: Date
    var createdAt: Date

    init(
        id: UUID = UUID(),
        beverageName: String,
        amountMg: Int,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.beverageName = beverageName
        self.amountMg = max(0, amountMg)
        self.timestamp = timestamp
        self.createdAt = Date()
    }
}
