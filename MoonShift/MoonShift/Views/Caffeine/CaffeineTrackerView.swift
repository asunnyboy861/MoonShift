import SwiftUI
import SwiftData
import Combine

@MainActor
final class CaffeineViewModel: ObservableObject {
    @Published var todayIntake: Int = 0
    @Published var currentLevel: Double = 0
    @Published var dailyLimit: Int = 200
    @Published var recentLogs: [CaffeineLog] = []
    @Published var cutoffTime: Date = Date()

    private let dataContext = SwiftDataContext.shared

    func load() {
        let logs = dataContext.fetchCaffeineLogs(days: 1)
        recentLogs = logs.sorted { $0.timestamp > $1.timestamp }
        todayIntake = CaffeineCalculator.calculateTodayIntake(logs: logs)
        currentLevel = CaffeineCalculator.calculateCurrentCaffeineLevel(logs: logs)
        dailyLimit = dataContext.fetchUserPreferences().dailyCaffeineLimitMg

        let todayPlans = dataContext.fetchSleepPlans(for: Date())
        cutoffTime = todayPlans.first?.caffeineCutoff ?? Date().addingTimeInterval(6 * 3600)
    }

    func logBeverage(_ beverage: CaffeineBeverage, customMg: Int? = nil) {
        let mg = customMg ?? beverage.defaultMg
        let log = CaffeineLog(
            beverageName: beverage == .custom ? "Custom" : beverage.displayName,
            amountMg: mg
        )
        dataContext.context.insert(log)
        dataContext.save()
        load()
    }

    func deleteLog(_ log: CaffeineLog) {
        dataContext.delete(log)
        load()
    }
}

struct CaffeineTrackerView: View {
    @StateObject private var viewModel = CaffeineViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var customMg: Int = 50

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    CaffeineStatusCard(
                        intake: viewModel.todayIntake,
                        level: viewModel.currentLevel,
                        limit: viewModel.dailyLimit,
                        cutoff: viewModel.cutoffTime
                    )

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Quick Log")
                            .font(.headline)
                            .foregroundStyle(Color.white)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(CaffeineBeverage.allCases) { beverage in
                                Button {
                                    if beverage == .custom {
                                        viewModel.logBeverage(beverage, customMg: customMg)
                                    } else {
                                        viewModel.logBeverage(beverage)
                                    }
                                } label: {
                                    HStack {
                                        Image(systemName: beverage.icon)
                                            .foregroundStyle(Color.caffeineBrown)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(beverage.displayName)
                                                .font(.subheadline)
                                                .foregroundStyle(Color.white)
                                            Text(beverage == .custom ? "\(customMg) mg" : "\(beverage.defaultMg) mg")
                                                .font(.caption)
                                                .foregroundStyle(Color.secondary)
                                        }
                                        Spacer()
                                    }
                                    .padding(12)
                                    .background(Color.white.opacity(0.05))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Log \(beverage.displayName), \(beverage.defaultMg) milligrams")
                            }
                        }
                    }
                    .padding(.horizontal)

                    if viewModel.recentLogs.count > 0 {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Today's Logs")
                                .font(.headline)
                                .foregroundStyle(Color.white)

                            ForEach(viewModel.recentLogs) { log in
                                HStack {
                                    Image(systemName: "cup.and.saucer.fill")
                                        .foregroundStyle(Color.caffeineBrown)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(log.beverageName)
                                            .font(.subheadline)
                                            .foregroundStyle(Color.white)
                                        Text("\(DateFormatters.formatTime(log.timestamp))")
                                            .font(.caption)
                                            .foregroundStyle(Color.secondary)
                                    }
                                    Spacer()
                                    Text("\(log.amountMg) mg")
                                        .font(.caption.bold())
                                        .foregroundStyle(Color.caffeineBrown)
                                    Button {
                                        viewModel.deleteLog(log)
                                    } label: {
                                        Image(systemName: "trash")
                                            .foregroundStyle(Color.secondary)
                                    }
                                    .accessibilityLabel("Delete log")
                                }
                                .padding(12)
                                .background(Color.white.opacity(0.05))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        .padding(.horizontal)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Custom Amount: \(customMg) mg")
                            .font(.caption)
                            .foregroundStyle(Color.secondary)
                        Stepper("Adjust", value: $customMg, in: 5...500, step: 5)
                            .labelsHidden()
                            .tint(Color.moonlightGold)
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
            }
            .background(Color.nightIndigoDeep.ignoresSafeArea())
            .navigationTitle("Caffeine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.moonlightGold)
                }
            }
            .onAppear {
                viewModel.load()
            }
        }
    }
}

struct CaffeineStatusCard: View {
    let intake: Int
    let level: Double
    let limit: Int
    let cutoff: Date

    var progress: Double {
        min(1.0, Double(intake) / Double(limit))
    }

    var isOverLimit: Bool {
        intake > limit
    }

    var isCutoffPassed: Bool {
        Date() >= cutoff
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "cup.and.saucer.fill")
                    .font(.title2)
                    .foregroundStyle(Color.caffeineBrown)
                Text("Today's Caffeine")
                    .font(.headline)
                    .foregroundStyle(Color.white)
                Spacer()
                Text("\(intake) / \(limit) mg")
                    .font(.subheadline.bold())
                    .foregroundStyle(isOverLimit ? Color.recoveryMid : Color.white)
            }

            ProgressView(value: progress)
                .tint(isOverLimit ? Color.recoveryMid : Color.caffeineBrown)

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Current Level")
                        .font(.caption2)
                        .foregroundStyle(Color.secondary)
                    Text(CaffeineCalculator.formatCaffeineLevel(level))
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.white)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Caffeine Cutoff")
                        .font(.caption2)
                        .foregroundStyle(Color.secondary)
                    Text(DateFormatters.formatTime(cutoff))
                        .font(.subheadline.bold())
                        .foregroundStyle(isCutoffPassed ? Color.recoveryMid : Color.recoveryGood)
                }
            }

            if isCutoffPassed {
                Text("Caffeine cutoff passed — protect your sleep window.")
                    .font(.caption)
                    .foregroundStyle(Color.recoveryMid)
            } else if isOverLimit {
                Text("Over daily limit — consider switching to water.")
                    .font(.caption)
                    .foregroundStyle(Color.recoveryMid)
            } else {
                Text("Within safe range.")
                    .font(.caption)
                    .foregroundStyle(Color.recoveryGood)
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
}
