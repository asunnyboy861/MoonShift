import SwiftUI

struct TodayView: View {
    @StateObject private var viewModel = TodayViewModel()
    @EnvironmentObject private var dataContext: SwiftDataContext
    @State private var showingAddShift = false
    @State private var showingCaffeineLog = false
    @State private var showingSleepLog = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    RecoveryGaugeView(score: viewModel.recoveryScore, recommendation: viewModel.todayPlan?.fatiguePrediction.recommendation ?? "")

                    if let shift = viewModel.todayShift {
                        ShiftCard(shift: shift)
                    } else {
                        NoShiftCard(onAddShift: { showingAddShift = true })
                    }

                    HStack(spacing: 12) {
                        StatusCard(
                            title: "Sleep",
                            icon: "bed.double.fill",
                            color: .sleepPurple,
                            mainText: viewModel.nextSleepText,
                            subText: viewModel.todayPlan.map { "\(DateFormatters.formatTime($0.sleepStart)) – \(DateFormatters.formatTime($0.sleepEnd))" } ?? "—"
                        )

                        StatusCard(
                            title: "Caffeine",
                            icon: "cup.and.saucer.fill",
                            color: .caffeineBrown,
                            mainText: "\(viewModel.todayCaffeineIntake) mg",
                            subText: viewModel.caffeineStatusText,
                            subColor: viewModel.caffeineStatusColor
                        )

                        StatusCard(
                            title: "Light",
                            icon: "sun.max.fill",
                            color: .lightYellow,
                            mainText: viewModel.lightGuidance.isEmpty ? "—" : "\(viewModel.lightGuidance.count)",
                            subText: viewModel.lightGuidance.isEmpty ? "No alerts" : "Guidance"
                        )
                    }
                    .padding(.horizontal)

                    if let transition = viewModel.transitionPlan {
                        TransitionPlanCard(transition: transition)
                            .padding(.horizontal)
                    }

                    if !viewModel.naps.isEmpty {
                        NapRecommendationCard(naps: viewModel.naps)
                            .padding(.horizontal)
                    }

                    TodayTimelineView(
                        plan: viewModel.todayPlan,
                        shift: viewModel.todayShift,
                        lightGuidance: viewModel.lightGuidance,
                        naps: viewModel.naps
                    )
                    .padding(.horizontal)

                    QuickActionsBar(
                        onLogCaffeine: { showingCaffeineLog = true },
                        onLogSleep: { showingSleepLog = true },
                        onAddShift: { showingAddShift = true }
                    )
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
            }
            .background(Color.nightIndigoDeep.ignoresSafeArea())
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.loadToday()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel("Refresh today's plan")
                }
            }
            .onAppear {
                viewModel.loadToday()
            }
            .refreshable {
                viewModel.loadToday()
            }
            .sheet(isPresented: $showingAddShift) {
                AddShiftView()
                    .onDisappear { viewModel.loadToday() }
            }
            .sheet(isPresented: $showingCaffeineLog) {
                CaffeineTrackerView()
                    .onDisappear { viewModel.loadToday() }
            }
            .sheet(isPresented: $showingSleepLog) {
                SleepLogView()
                    .onDisappear { viewModel.loadToday() }
            }
        }
    }
}

struct NoShiftCard: View {
    let onAddShift: () -> Void

    var body: some View {
        Button(action: onAddShift) {
            VStack(spacing: 8) {
                Image(systemName: "calendar.badge.plus")
                    .font(.title)
                    .foregroundStyle(Color.moonlightGold)
                Text("No shift today")
                    .font(.headline)
                    .foregroundStyle(Color.white)
                Text("Tap to add your shift and generate a sleep plan")
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .padding(.horizontal)
        .accessibilityLabel("Add a shift for today")
    }
}

struct QuickActionsBar: View {
    let onLogCaffeine: () -> Void
    let onLogSleep: () -> Void
    let onAddShift: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            QuickActionButton(icon: "cup.and.saucer.fill", label: "Log Caffeine", color: .caffeineBrown, action: onLogCaffeine)
            QuickActionButton(icon: "bed.double.fill", label: "Log Sleep", color: .sleepPurple, action: onLogSleep)
            QuickActionButton(icon: "calendar.badge.plus", label: "Add Shift", color: .moonlightGold, action: onAddShift)
        }
    }
}

struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(color)
                Text(label)
                    .font(.caption)
                    .foregroundStyle(Color.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
