import Foundation
import SwiftData
import Combine

@MainActor
final class SwiftDataContext: ObservableObject {
    static let shared = SwiftDataContext()

    let container: ModelContainer
    var context: ModelContext { container.mainContext }

    private init() {
        do {
            container = try ModelContainer(
                for: Shift.self, SleepPlan.self, SleepLog.self, CaffeineLog.self, UserPreferences.self, RotationTemplate.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: false)
            )
        } catch {
            do {
                container = try ModelContainer(
                    for: Shift.self, SleepPlan.self, SleepLog.self, CaffeineLog.self, UserPreferences.self, RotationTemplate.self,
                    configurations: ModelConfiguration(isStoredInMemoryOnly: true)
                )
            } catch {
                fatalError("Failed to create ModelContainer: \(error)")
            }
        }
    }

    func fetchShifts(for date: Date) -> [Shift] {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? date
        let descriptor = FetchDescriptor<Shift>(
            predicate: #Predicate { $0.date >= dayStart && $0.date < dayEnd },
            sortBy: [SortDescriptor(\.startTime)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func fetchShifts(forRange start: Date, end: Date) -> [Shift] {
        let descriptor = FetchDescriptor<Shift>(
            predicate: #Predicate { $0.date >= start && $0.date < end },
            sortBy: [SortDescriptor(\.date), SortDescriptor(\.startTime)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func fetchSleepPlans(for date: Date) -> [SleepPlan] {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? date
        let descriptor = FetchDescriptor<SleepPlan>(
            predicate: #Predicate { $0.date >= dayStart && $0.date < dayEnd }
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func fetchSleepLogs(days: Int = 7) -> [SleepLog] {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let descriptor = FetchDescriptor<SleepLog>(
            predicate: #Predicate { $0.startTime >= startDate },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func fetchCaffeineLogs(days: Int = 7) -> [CaffeineLog] {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let descriptor = FetchDescriptor<CaffeineLog>(
            predicate: #Predicate { $0.timestamp >= startDate },
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func fetchUserPreferences() -> UserPreferences {
        let descriptor = FetchDescriptor<UserPreferences>()
        if let prefs = try? context.fetch(descriptor).first {
            return prefs
        }
        let newPrefs = UserPreferences()
        context.insert(newPrefs)
        try? context.save()
        return newPrefs
    }

    func save() {
        try? context.save()
    }

    func delete<T: PersistentModel>(_ object: T) {
        context.delete(object)
        try? context.save()
    }
}
