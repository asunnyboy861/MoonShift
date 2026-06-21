import SwiftUI
import Combine

@MainActor
final class WeekViewModel: ObservableObject {
    @Published var weekData: [DayData] = []
    @Published var isLoading = false

    struct DayData: Identifiable {
        let id = UUID()
        let date: Date
        let shift: Shift?
        let sleepPlan: SleepPlan?
    }

    private let dataContext = SwiftDataContext.shared

    func loadWeek() {
        isLoading = true
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var days: [DayData] = []

        for offset in 0..<7 {
            let date = calendar.date(byAdding: .day, value: offset, to: today) ?? today
            let shifts = dataContext.fetchShifts(for: date)
            let plans = dataContext.fetchSleepPlans(for: date)
            days.append(DayData(date: date, shift: shifts.first, sleepPlan: plans.first))
        }

        weekData = days
        isLoading = false
    }
}

struct WeekView: View {
    @StateObject private var viewModel = WeekViewModel()
    @State private var showingAddShift = false
    @State private var selectedDate: Date?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(viewModel.weekData) { day in
                        WeekDayCard(day: day, onAddShift: {
                            selectedDate = day.date
                            showingAddShift = true
                        })
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
            }
            .background(Color.nightIndigoDeep.ignoresSafeArea())
            .navigationTitle("This Week")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddShift = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add shift")
                }
            }
            .onAppear {
                viewModel.loadWeek()
            }
            .refreshable {
                viewModel.loadWeek()
            }
            .sheet(isPresented: $showingAddShift) {
                AddShiftView(initialDate: selectedDate ?? Date())
                    .onDisappear {
                        viewModel.loadWeek()
                        selectedDate = nil
                    }
            }
        }
    }
}

struct WeekDayCard: View {
    let day: WeekViewModel.DayData
    let onAddShift: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(DateFormatters.formatDay(day.date))
                        .font(.headline)
                        .foregroundStyle(Color.white)
                    Text(day.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(Color.secondary)
                }

                Spacer()

                if let shift = day.shift {
                    HStack(spacing: 6) {
                        Image(systemName: shift.shiftType.icon)
                            .foregroundStyle(Color.moonlightGold)
                        Text(shift.shiftType.displayName)
                            .font(.caption)
                            .foregroundStyle(Color.white)
                    }
                } else {
                    Button("Add Shift", action: onAddShift)
                        .font(.caption)
                        .foregroundStyle(Color.moonlightGold)
                }
            }

            if let plan = day.sleepPlan {
                Divider()

                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "bed.double.fill")
                            .foregroundStyle(Color.sleepPurple)
                        Text("\(DateFormatters.formatTime(plan.sleepStart)) – \(DateFormatters.formatTime(plan.sleepEnd))")
                            .font(.caption)
                            .foregroundStyle(Color.white)
                    }

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "gauge.with.needle")
                            .foregroundStyle(RecoveryLevel.from(score: plan.fatiguePrediction.score).color)
                        Text("\(plan.fatiguePrediction.score)")
                            .font(.caption.bold())
                            .foregroundStyle(Color.white)
                    }
                }
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
