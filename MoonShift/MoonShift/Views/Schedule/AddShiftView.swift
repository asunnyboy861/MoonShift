import SwiftUI
import SwiftData

struct AddShiftView: View {
    var initialDate: Date = Date()

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var dataContext: SwiftDataContext

    @State private var selectedType: ShiftType = .day
    @State private var shiftDate: Date = Date()
    @State private var startTime: Date = Date()
    @State private var endTime: Date = Date()
    @State private var label: String = ""
    @State private var showingRotation = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Shift Type") {
                    ForEach([ShiftType.day, .evening, .night, .custom, .off]) { type in
                        Button {
                            selectedType = type
                            applyTemplate(type)
                        } label: {
                            HStack {
                                Image(systemName: type.icon)
                                    .foregroundStyle(Color.moonlightGold)
                                Text(type.displayName)
                                    .foregroundStyle(Color.white)
                                Spacer()
                                if selectedType == type {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Color.moonlightGold)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }

                Section("Schedule") {
                    DatePicker("Date", selection: $shiftDate, displayedComponents: .date)
                    DatePicker("Start", selection: $startTime, displayedComponents: .hourAndMinute)
                    DatePicker("End", selection: $endTime, displayedComponents: .hourAndMinute)
                }

                Section("Optional") {
                    TextField("Label (e.g. Trauma Bay)", text: $label)
                }

                Section {
                    Button("Use Rotation Pattern") {
                        showingRotation = true
                    }
                    .foregroundStyle(Color.moonlightGold)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.nightIndigoDeep.ignoresSafeArea())
            .navigationTitle("Add Shift")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { saveShift() }
                        .foregroundStyle(Color.moonlightGold)
                        .bold()
                }
            }
            .onAppear {
                shiftDate = initialDate
                applyTemplate(selectedType)
            }
            .sheet(isPresented: $showingRotation) {
                RotationTemplateView(onApply: { template, startDate in
                    applyRotation(template, startDate: startDate)
                    dismiss()
                })
            }
        }
    }

    private func applyTemplate(_ type: ShiftType) {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: shiftDate)
        switch type {
        case .day:
            startTime = calendar.date(bySettingHour: 6, minute: 0, second: 0, of: dayStart) ?? dayStart
            endTime = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: dayStart) ?? dayStart
        case .evening:
            startTime = calendar.date(bySettingHour: 14, minute: 0, second: 0, of: dayStart) ?? dayStart
            endTime = calendar.date(bySettingHour: 22, minute: 0, second: 0, of: dayStart) ?? dayStart
        case .night:
            startTime = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: dayStart) ?? dayStart
            endTime = calendar.date(bySettingHour: 6, minute: 0, second: 0, of: dayStart.addingCalendarDays(1)) ?? dayStart
        case .custom, .off:
            break
        }
    }

    private func saveShift() {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: shiftDate)

        let shift = Shift(
            shiftType: selectedType,
            startTime: startTime,
            endTime: endTime,
            date: dayStart,
            label: label,
            colorHex: "#7B68EE",
            commuteMinutes: dataContext.fetchUserPreferences().commuteMinutes
        )
        dataContext.context.insert(shift)
        dataContext.save()
        dismiss()
    }

    private func applyRotation(_ template: RotationTemplate, startDate: Date) {
        let calendar = Calendar.current
        let prefs = dataContext.fetchUserPreferences()
        var currentDate = calendar.startOfDay(for: startDate)

        for cycle in template.cycles {
            for _ in 0..<cycle.days {
                let startHour: Int
                let endHour: Int
                let endDayOffset: Int

                switch cycle.shiftType {
                case .day:
                    startHour = 6; endHour = 18; endDayOffset = 0
                case .evening:
                    startHour = 14; endHour = 22; endDayOffset = 0
                case .night:
                    startHour = 18; endHour = 6; endDayOffset = 1
                case .custom, .off:
                    startHour = 9; endHour = 17; endDayOffset = 0
                }

                if cycle.shiftType != .off {
                    let startTime = calendar.date(bySettingHour: startHour, minute: 0, second: 0, of: currentDate) ?? currentDate
                    let endTime = calendar.date(bySettingHour: endHour, minute: 0, second: 0, of: currentDate.addingCalendarDays(endDayOffset)) ?? currentDate

                    let shift = Shift(
                        shiftType: cycle.shiftType,
                        startTime: startTime,
                        endTime: endTime,
                        date: currentDate,
                        label: cycle.shiftType.displayName,
                        commuteMinutes: prefs.commuteMinutes
                    )
                    dataContext.context.insert(shift)
                }

                currentDate = currentDate.addingCalendarDays(1)
            }
        }

        dataContext.save()
    }
}

struct RotationTemplateView: View {
    let onApply: (RotationTemplate, Date) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTemplate: RotationTemplate?
    @State private var startDate = Date()

    var body: some View {
        NavigationStack {
            Form {
                Section("Start Date") {
                    DatePicker("Start", selection: $startDate, displayedComponents: .date)
                }

                Section("Patterns") {
                    ForEach(RotationTemplate.presets, id: \.name) { template in
                        Button {
                            selectedTemplate = template
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(template.name)
                                        .font(.headline)
                                        .foregroundStyle(Color.white)
                                    Text("\(template.totalDays)-day cycle")
                                        .font(.caption)
                                        .foregroundStyle(Color.secondary)
                                }
                                Spacer()
                                if selectedTemplate?.name == template.name {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Color.moonlightGold)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.nightIndigoDeep.ignoresSafeArea())
            .navigationTitle("Rotation Pattern")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Apply") {
                        if let template = selectedTemplate {
                            onApply(template, startDate)
                            dismiss()
                        }
                    }
                    .foregroundStyle(Color.moonlightGold)
                    .bold()
                    .disabled(selectedTemplate == nil)
                }
            }
        }
    }
}
