import Foundation
import HealthKit
import SwiftData
import Combine

@MainActor
final class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()

    private let healthStore = HKHealthStore()
    private let sleepType = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis)!
    private let hrvType = HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!
    private let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
    private let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!

    @Published var isAuthorized = false
    @Published var lastSyncDate: Date?

    private init() {
        isAuthorized = HKHealthStore.isHealthDataAvailable()
    }

    func requestAuthorization() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else {
            return false
        }

        let readTypes: Set<HKObjectType> = [sleepType, hrvType, heartRateType, stepType]
        let writeTypes: Set<HKSampleType> = [sleepType]

        do {
            try await healthStore.requestAuthorization(toShare: writeTypes, read: readTypes)
            await MainActor.run {
                self.isAuthorized = true
            }
            return true
        } catch {
            return false
        }
    }

    func fetchSleepData(from startDate: Date, to endDate: Date = Date()) async -> [SleepLog] {
        guard isAuthorized else { return [] }

        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sortDescriptor]) { _, results, _ in
                guard let samples = results as? [HKCategorySample] else {
                    continuation.resume(returning: [])
                    return
                }

                let sleepLogs = samples.compactMap { sample -> SleepLog? in
                    let value = sample.value
                    guard value == HKCategoryValueSleepAnalysis.asleepCore.rawValue ||
                          value == HKCategoryValueSleepAnalysis.asleepDeep.rawValue ||
                          value == HKCategoryValueSleepAnalysis.asleepREM.rawValue else {
                        return nil
                    }
                    return SleepLog(
                        startTime: sample.startDate,
                        endTime: sample.endDate,
                        source: .healthKit
                    )
                }

                continuation.resume(returning: sleepLogs)
            }
            healthStore.execute(query)
        }
    }

    func writeSleepPlan(start: Date, end: Date) async -> Bool {
        guard isAuthorized else { return false }

        let categoryValue = HKCategoryValueSleepAnalysis.asleepCore
        let sample = HKCategorySample(
            type: sleepType,
            value: categoryValue.rawValue,
            start: start,
            end: end
        )

        do {
            try await healthStore.save(sample)
            return true
        } catch {
            return false
        }
    }

    func syncSleepLogs(context: ModelContext, days: Int = 7) async {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()

        let healthKitLogs = await fetchSleepData(from: startDate)

        await MainActor.run {
            let existingFetch = FetchDescriptor<SleepLog>(
                predicate: #Predicate { $0.sourceRaw == "healthKit" && $0.startTime >= startDate }
            )
            let existing = (try? context.fetch(existingFetch)) ?? []
            for log in existing {
                context.delete(log)
            }

            for log in healthKitLogs {
                context.insert(log)
            }

            try? context.save()
            self.lastSyncDate = Date()
        }
    }
}
