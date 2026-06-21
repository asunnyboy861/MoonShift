import SwiftUI

struct RecoveryGaugeView: View {
    let score: Int
    let recommendation: String

    var level: RecoveryLevel { RecoveryLevel.from(score: score) }

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: CGFloat(score) / 100)
                    .stroke(level.color, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.6), value: score)

                VStack(spacing: 2) {
                    Text("\(score)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.white)
                    Text("Recovery")
                        .font(.caption)
                        .foregroundStyle(Color.secondary)
                }
            }
            .frame(width: 160, height: 160)
            .accessibilityLabel("Recovery score \(score) out of 100. \(level.label)")

            VStack(spacing: 4) {
                Text(level.label)
                    .font(.headline)
                    .foregroundStyle(level.color)
                if !recommendation.isEmpty {
                    Text(recommendation)
                        .font(.caption)
                        .foregroundStyle(Color.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }
            }
        }
        .padding(.vertical, 16)
    }
}

struct StatusCard: View {
    let title: String
    let icon: String
    let color: Color
    let mainText: String
    let subText: String
    var subColor: Color = .secondary

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Spacer()
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
            }

            Text(mainText)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(subText)
                .font(.caption2)
                .foregroundStyle(subColor)
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ShiftCard: View {
    let shift: Shift

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: shift.shiftType.icon)
                .font(.title2)
                .foregroundStyle(Color.moonlightGold)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(shift.shiftType.displayName)
                    .font(.headline)
                    .foregroundStyle(Color.white)
                Text("\(DateFormatters.formatTime(shift.startTime)) – \(DateFormatters.formatTime(shift.endTime))")
                    .font(.subheadline)
                    .foregroundStyle(Color.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(DateFormatters.formatDuration(minutes: Int(shift.durationHours * 60)))
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
                Text("shift")
                    .font(.caption2)
                    .foregroundStyle(Color.secondary)
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
        .accessibilityLabel("\(shift.shiftType.displayName) from \(DateFormatters.formatTime(shift.startTime)) to \(DateFormatters.formatTime(shift.endTime))")
    }
}

struct NapRecommendationCard: View {
    let naps: [NapPlan]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "moon.zzz.fill")
                    .foregroundStyle(Color.sleepPurple)
                Text("Nap Recommendation")
                    .font(.headline)
                    .foregroundStyle(Color.white)
                Spacer()
            }

            ForEach(naps) { nap in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(NapOptimizer.formatNapDuration(nap.durationMinutes)) • \(nap.napType)")
                            .font(.subheadline)
                            .foregroundStyle(Color.moonlightGold)
                        Text("\(DateFormatters.formatTime(nap.startTime)) – \(DateFormatters.formatTime(nap.endTime))")
                            .font(.caption)
                            .foregroundStyle(Color.secondary)
                    }
                    Spacer()
                    Image(systemName: NapOptimizer.napTypeIcon(nap.napType))
                        .foregroundStyle(Color.sleepPurple)
                }
                Text(nap.reason)
                    .font(.caption)
                    .foregroundStyle(Color.secondary)

                if nap.id != naps.last?.id {
                    Divider()
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct TransitionPlanCard: View {
    let transition: TransitionPlan

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "arrow.triangle.swap")
                    .foregroundStyle(Color.moonlightGold)
                Text("Transition Day Plan")
                    .font(.headline)
                    .foregroundStyle(Color.white)
                Spacer()
            }

            Text(transition.summary)
                .font(.caption)
                .foregroundStyle(Color.secondary)

            ForEach(transition.phases) { phase in
                VStack(alignment: .leading, spacing: 4) {
                    Text(phase.title)
                        .font(.subheadline)
                        .foregroundStyle(Color.moonlightGold)
                    Text("Sleep: \(DateFormatters.formatTime(phase.sleepStart)) – \(DateFormatters.formatTime(phase.sleepEnd))")
                        .font(.caption)
                        .foregroundStyle(Color.white)
                    Text("Light: \(phase.lightStrategy)")
                        .font(.caption2)
                        .foregroundStyle(Color.secondary)
                    Text("Caffeine: \(phase.caffeineStrategy)")
                        .font(.caption2)
                        .foregroundStyle(Color.secondary)
                }
                if phase.id != transition.phases.last?.id {
                    Divider()
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct TodayTimelineView: View {
    let plan: SleepPlan?
    let shift: Shift?
    let lightGuidance: [LightEvent]
    let naps: [NapPlan]

    struct TimelineItem: Identifiable {
        let id = UUID()
        let time: Date
        let icon: String
        let color: Color
        let title: String
        let subtitle: String
    }

    var items: [TimelineItem] {
        var result: [TimelineItem] = []
        if let shift = shift {
            result.append(TimelineItem(time: shift.startTime, icon: shift.shiftType.icon, color: .moonlightGold, title: "Shift Starts", subtitle: shift.shiftType.displayName))
            result.append(TimelineItem(time: shift.endTime, icon: "arrow.right.circle", color: .moonlightGold, title: "Shift Ends", subtitle: "Wind down soon"))
        }
        for nap in naps {
            result.append(TimelineItem(time: nap.startTime, icon: NapOptimizer.napTypeIcon(nap.napType), color: .sleepPurple, title: "Nap: \(nap.napType)", subtitle: NapOptimizer.formatNapDuration(nap.durationMinutes)))
        }
        if let plan = plan {
            result.append(TimelineItem(time: plan.sleepStart, icon: "bed.double.fill", color: .sleepPurple, title: "Sleep Window", subtitle: "Bedtime"))
            result.append(TimelineItem(time: plan.sleepEnd, icon: "sun.max.fill", color: .lightYellow, title: "Wake Up", subtitle: "Start your day"))
        }
        for event in lightGuidance {
            result.append(TimelineItem(time: event.time, icon: event.icon, color: event.action == .seek ? .lightYellow : .sleepPurple, title: event.action == .seek ? "Seek Light" : "Avoid Light", subtitle: event.reason))
        }
        return result.sorted { $0.time < $1.time }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "list.bullet.rectangle")
                    .foregroundStyle(Color.moonlightGold)
                Text("Today's Timeline")
                    .font(.headline)
                    .foregroundStyle(Color.white)
                Spacer()
            }

            if items.isEmpty {
                Text("No events scheduled. Add a shift to see your timeline.")
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
                    .padding(.vertical, 8)
            } else {
                ForEach(items) { item in
                    HStack(spacing: 12) {
                        VStack {
                            Image(systemName: item.icon)
                                .foregroundStyle(item.color)
                            if item.id != items.last?.id {
                                Rectangle()
                                    .fill(Color.white.opacity(0.1))
                                    .frame(width: 1)
                            }
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title)
                                .font(.subheadline)
                                .foregroundStyle(Color.white)
                            Text(item.subtitle)
                                .font(.caption)
                                .foregroundStyle(Color.secondary)
                                .lineLimit(2)
                        }

                        Spacer()

                        Text(DateFormatters.formatTime(item.time))
                            .font(.caption)
                            .foregroundStyle(Color.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
