import SwiftUI
import SwiftData

struct SleepLogView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var dataContext: SwiftDataContext
    @State private var sleepStart: Date = Date().addingTimeInterval(-7 * 3600)
    @State private var sleepEnd: Date = Date()
    @State private var quality: SleepQuality = .good
    @State private var recentLogs: [SleepLog] = []

    var body: some View {
        NavigationStack {
            Form {
                Section("Log Sleep") {
                    DatePicker("Start", selection: $sleepStart)
                    DatePicker("End", selection: $sleepEnd)
                }

                Section("Quality") {
                    HStack {
                        ForEach(SleepQuality.allCases) { q in
                            Button {
                                quality = q
                            } label: {
                                VStack(spacing: 4) {
                                    Text(q.emoji)
                                        .font(.title)
                                    Text(q.displayName)
                                        .font(.caption)
                                }
                                .foregroundStyle(quality == q ? Color.nightIndigo : Color.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(quality == q ? Color.moonlightGold : Color.white.opacity(0.05))
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Quality: \(q.displayName)")
                        }
                    }
                }

                Section("Recent Sleep Logs") {
                    if recentLogs.isEmpty {
                        Text("No logs yet. Log your sleep above.")
                            .font(.caption)
                            .foregroundStyle(Color.secondary)
                    } else {
                        ForEach(recentLogs, id: \.id) { log in
                            SleepLogRowView(log: log)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.nightIndigoDeep.ignoresSafeArea())
            .navigationTitle("Log Sleep")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { saveLog() }
                        .foregroundStyle(Color.moonlightGold)
                        .bold()
                }
            }
            .onAppear {
                loadLogs()
            }
        }
    }

    private func loadLogs() {
        recentLogs = dataContext.fetchSleepLogs(days: 7).sorted { $0.startTime > $1.startTime }
    }

    private func saveLog() {
        let log = SleepLog(
            startTime: sleepStart,
            endTime: sleepEnd,
            source: .manual,
            quality: quality
        )
        dataContext.context.insert(log)
        dataContext.save()
        dismiss()
    }
}

struct SleepLogRowView: View {
    let log: SleepLog

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                let timeText = DateFormatters.formatTime(log.startTime) + " – " + DateFormatters.formatTime(log.endTime)
                Text(timeText)
                    .font(.subheadline)
                    .foregroundStyle(Color.white)
                Text(DateFormatters.formatDuration(minutes: log.durationMinutes))
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
            }
            Spacer()
            if let q = log.quality {
                Text(q.emoji)
            }
            Text(log.source.rawValue.capitalized)
                .font(.caption2)
                .foregroundStyle(Color.secondary)
        }
    }
}
