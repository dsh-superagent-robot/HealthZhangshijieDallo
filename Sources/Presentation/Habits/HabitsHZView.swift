// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct HabitsHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue

    @State private var showEditorHZValue = false
    @State private var editHabitIDHZValue: UUID?
    @State private var weekAnchorHZValue = Date()
    @State private var deleteCandidateHZValue: HabitHZRecord?

    private var habitsHZValue: [HabitHZRecord] {
        storeHZValue.snapshotHZValue.habitHZRecords.sorted { $0.habitHZCreatedDate < $1.habitHZCreatedDate }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Button {
                    openNewHZ()
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("新建习惯")
                            .font(.hzSubheadline.weight(.semibold))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(HZTheme.accentHZRed)
                    .padding(14)
                    .background(HZTheme.cardHZBackground)
                    .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("addHabitInline")
                weekCalendarHZ
                if habitsHZValue.isEmpty {
                    HZCardHZ {
                        HZEmptyStateHZ(
                            symbolHZValue: "checkmark.circle",
                            titleHZValue: "还没有习惯",
                            messageHZValue: "从喝水、散步或呼吸开始，建立属于你的每日节奏。",
                            actionTitleHZValue: "新建习惯",
                            actionHZValue: { openNewHZ() }
                        )
                    }
                } else {
                    ForEach(habitsHZValue) { habitHZValue in
                        habitRowHZ(habitHZValue)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 26)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("习惯追踪")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    openNewHZ()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                }
                .accessibilityIdentifier("addHabit")
            }
        }
        .sheet(isPresented: $showEditorHZValue) {
            NavigationStack {
                HabitEditorHZView(habitIDHZValue: editHabitIDHZValue)
            }
        }
        .confirmationDialog("删除这个习惯？", isPresented: Binding(
            get: { deleteCandidateHZValue != nil },
            set: { if !$0 { deleteCandidateHZValue = nil } }
        ), titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                if let deleteCandidateHZValue { deleteHZ(deleteCandidateHZValue) }
                deleteCandidateHZValue = nil
            }
            Button("取消", role: .cancel) { deleteCandidateHZValue = nil }
        } message: {
            Text("删除后该习惯的打卡记录也会一并移除。")
        }
        .accessibilityIdentifier("habitsScreen")
    }

    private var weekCalendarHZ: some View {
        let calendarHZValue = Calendar.current
        let weekStartHZValue = startOfWeekHZ(weekAnchorHZValue)
        return HZCardHZ {
            VStack(spacing: 10) {
                HStack {
                    Button {
                        weekAnchorHZValue = calendarHZValue.date(byAdding: .day, value: -7, to: weekAnchorHZValue) ?? weekAnchorHZValue
                    } label: {
                        Image(systemName: "chevron.left").font(.system(size: 13, weight: .semibold))
                    }
                    Spacer()
                    Text("\(HZFormatHZ.shortDateHZ(weekStartHZValue)) – \(HZFormatHZ.shortDateHZ(calendarHZValue.date(byAdding: .day, value: 6, to: weekStartHZValue) ?? weekStartHZValue))")
                        .font(.hzSubheadline.weight(.semibold))
                        .foregroundStyle(HZTheme.primaryHZText)
                    Spacer()
                    Button {
                        weekAnchorHZValue = calendarHZValue.date(byAdding: .day, value: 7, to: weekAnchorHZValue) ?? weekAnchorHZValue
                    } label: {
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold))
                    }
                }
                .foregroundStyle(HZTheme.accentHZRed)
                HStack(spacing: 6) {
                    ForEach(0..<7, id: \.self) { indexHZValue in
                        if let dayHZValue = calendarHZValue.date(byAdding: .day, value: indexHZValue, to: weekStartHZValue) {
                            let isTodayHZValue = calendarHZValue.isDateInToday(dayHZValue)
                            let completedHZValue = isDayCompletedHZ(dayHZValue)
                            VStack(spacing: 4) {
                                Text(weekdayShortHZ(indexHZValue))
                                    .font(.hzCaption2)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                                Text("\(calendarHZValue.component(.day, from: dayHZValue))")
                                    .font(.hzCaption.weight(.semibold))
                                    .foregroundStyle(isTodayHZValue ? .white : HZTheme.primaryHZText)
                                    .frame(width: 30, height: 30)
                                    .background(isTodayHZValue ? HZTheme.heartHZRed : Color.clear)
                                    .clipShape(Circle())
                                Circle()
                                    .fill(completedHZValue ? HZTheme.accentHZGreen : Color.clear)
                                    .frame(width: 5, height: 5)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
        }
    }

    private func habitRowHZ(_ habitHZValue: HabitHZRecord) -> some View {
        HZCardHZ(paddingHZValue: 14) {
            HStack(spacing: 13) {
                Button {
                    editHabitIDHZValue = habitHZValue.habitHZID
                    showEditorHZValue = true
                } label: {
                    HStack(spacing: 13) {
                        ZStack {
                            HZProgressRingHZ(
                                progressHZValue: progressHZ(habitHZValue),
                                lineWidthHZValue: 6,
                                tintHZValue: HZTheme.habitColorHZ(habitHZValue.habitHZColor)
                            )
                            .frame(width: 54, height: 54)
                            Text("\(completedCountHZ(habitHZValue))/\(targetCountHZ(habitHZValue))")
                                .font(.system(size: 11, weight: .bold, design: .rounded).monospacedDigit())
                                .foregroundStyle(HZTheme.primaryHZText)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 5) {
                                Image(systemName: habitHZValue.habitHZSymbol)
                                    .font(.system(size: 12))
                                    .foregroundStyle(HZTheme.habitColorHZ(habitHZValue.habitHZColor))
                                Text(habitHZValue.habitHZName)
                                    .font(.hzHeadline)
                                    .foregroundStyle(HZTheme.primaryHZText)
                            }
                            Text(repeatDescriptionHZ(habitHZValue))
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Button {
                    toggleTodayHZ(habitHZValue)
                } label: {
                    Image(systemName: isTodayCompletedHZ(habitHZValue) ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 27))
                        .foregroundStyle(isTodayCompletedHZ(habitHZValue) ? HZTheme.accentHZGreen : HZTheme.secondaryHZSurface)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("habitCheck_\(habitHZValue.habitHZID.uuidString)")
            }
        }
        .contextMenu {
            Button(role: .destructive) {
                deleteCandidateHZValue = habitHZValue
            } label: {
                Label("删除习惯", systemImage: "trash")
            }
        }
    }

    private func openNewHZ() {
        editHabitIDHZValue = nil
        showEditorHZValue = true
    }

    private func deleteHZ(_ habitHZValue: HabitHZRecord) {
        Task {
            await storeHZValue.applyQuietlyHZ(.deleteHabitHZRecord(habitHZValue.habitHZID))
        }
    }

    private func toggleTodayHZ(_ habitHZValue: HabitHZRecord) {
        let calendarHZValue = Calendar.current
        let existingHZValue = storeHZValue.snapshotHZValue.habitLogHZRecords.first {
            $0.habitLogHZHabitID == habitHZValue.habitHZID && calendarHZValue.isDateInToday($0.habitLogHZDate)
        }
        let logHZValue = HabitLogHZRecord(
            habitLogHZID: existingHZValue?.habitLogHZID ?? UUID(),
            habitLogHZHabitID: habitHZValue.habitHZID,
            habitLogHZDate: Date(),
            habitLogHZCompleted: !(existingHZValue?.habitLogHZCompleted ?? false)
        )
        Task { await storeHZValue.applyQuietlyHZ(.setHabitLogHZRecord(logHZValue)) }
    }

    private func isTodayCompletedHZ(_ habitHZValue: HabitHZRecord) -> Bool {
        storeHZValue.snapshotHZValue.habitLogHZRecords.contains {
            $0.habitLogHZHabitID == habitHZValue.habitHZID && Calendar.current.isDateInToday($0.habitLogHZDate) && $0.habitLogHZCompleted
        }
    }

    private func isDayCompletedHZ(_ dayHZValue: Date) -> Bool {
        storeHZValue.snapshotHZValue.habitLogHZRecords.contains {
            Calendar.current.isDate($0.habitLogHZDate, inSameDayAs: dayHZValue) && $0.habitLogHZCompleted
        }
    }

    private func completedCountHZ(_ habitHZValue: HabitHZRecord) -> Int {
        let calendarHZValue = Calendar.current
        let intervalHZValue: DateInterval
        if habitHZValue.habitHZRepeat.repeatHZWeekly {
            intervalHZValue = currentWeekIntervalHZ()
        } else {
            intervalHZValue = calendarHZValue.dateInterval(of: .month, for: Date()) ?? DateInterval(start: Date(), duration: 86400)
        }
        return storeHZValue.snapshotHZValue.habitLogHZRecords.filter {
            $0.habitLogHZHabitID == habitHZValue.habitHZID && $0.habitLogHZCompleted && intervalHZValue.contains($0.habitLogHZDate)
        }.count
    }

    private func targetCountHZ(_ habitHZValue: HabitHZRecord) -> Int {
        if habitHZValue.habitHZRepeat.repeatHZWeekly {
            return max(habitHZValue.habitHZRepeat.repeatHZWeekdays.filter { $0 }.count, 1)
        }
        return Calendar.current.range(of: .day, in: .month, for: Date())?.count ?? 30
    }

    private func progressHZ(_ habitHZValue: HabitHZRecord) -> Double {
        min(Double(completedCountHZ(habitHZValue)) / Double(max(targetCountHZ(habitHZValue), 1)), 1)
    }

    private func repeatDescriptionHZ(_ habitHZValue: HabitHZRecord) -> String {
        if habitHZValue.habitHZRepeat.repeatHZWeekly {
            let namesHZValue = ["一", "二", "三", "四", "五", "六", "日"]
            let selectedHZValue = habitHZValue.habitHZRepeat.repeatHZWeekdays.enumerated().filter { $0.element }.map { namesHZValue[$0.offset] }
            return selectedHZValue.isEmpty ? "每周" : "每周\(selectedHZValue.joined(separator: "、"))"
        }
        return "每月"
    }

    private func weekdayShortHZ(_ indexHZValue: Int) -> String {
        ["一", "二", "三", "四", "五", "六", "日"][indexHZValue]
    }

    private func startOfWeekHZ(_ dateHZValue: Date) -> Date {
        let calendarHZValue = Calendar.current
        let startOfDayHZValue = calendarHZValue.startOfDay(for: dateHZValue)
        let weekdayHZValue = calendarHZValue.component(.weekday, from: startOfDayHZValue)
        let offsetHZValue = (weekdayHZValue + 5) % 7
        return calendarHZValue.date(byAdding: .day, value: -offsetHZValue, to: startOfDayHZValue) ?? startOfDayHZValue
    }

    private func currentWeekIntervalHZ() -> DateInterval {
        let startHZValue = startOfWeekHZ(Date())
        return DateInterval(start: startHZValue, duration: 7 * 86400)
    }
}

struct HabitPresetHZ: Identifiable {
    let idHZValue: String
    let nameHZValue: String
    let symbolHZValue: String
    let colorHZValue: HabitColorHZ

    var id: String { idHZValue }
}

enum HabitPresetsHZ {
    static let allHZ: [HabitPresetHZ] = [
        HabitPresetHZ(idHZValue: "water", nameHZValue: "喝水", symbolHZValue: "drop.fill", colorHZValue: .blueHZColor),
        HabitPresetHZ(idHZValue: "yoga", nameHZValue: "瑜伽", symbolHZValue: "figure.yoga", colorHZValue: .orangeHZColor),
        HabitPresetHZ(idHZValue: "meditation", nameHZValue: "冥想", symbolHZValue: "brain.head.profile", colorHZValue: .greenHZColor),
        HabitPresetHZ(idHZValue: "walk", nameHZValue: "散步", symbolHZValue: "figure.walk", colorHZValue: .blueHZColor),
        HabitPresetHZ(idHZValue: "running", nameHZValue: "跑步", symbolHZValue: "figure.run", colorHZValue: .redHZColor),
        HabitPresetHZ(idHZValue: "cycling", nameHZValue: "骑行", symbolHZValue: "bicycle", colorHZValue: .orangeHZColor),
        HabitPresetHZ(idHZValue: "stretch", nameHZValue: "快速拉伸", symbolHZValue: "figure.flexibility", colorHZValue: .greenHZColor),
        HabitPresetHZ(idHZValue: "breathing", nameHZValue: "呼吸", symbolHZValue: "wind", colorHZValue: .pinkHZColor),
        HabitPresetHZ(idHZValue: "cold", nameHZValue: "冷水澡", symbolHZValue: "snowflake", colorHZValue: .blueHZColor)
    ]
}

struct HabitEditorHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var notificationHZValue: NotificationHZManager
    @Environment(\.dismiss) private var dismissHZValue

    let habitIDHZValue: UUID?

    @State private var nameHZValue = ""
    @State private var symbolHZValue = "checkmark.circle.fill"
    @State private var colorHZValue: HabitColorHZ = .blueHZColor
    @State private var startDateHZValue = Date()
    @State private var isWeeklyHZValue = true
    @State private var weekdaysHZValue = [true, true, true, true, true, false, false]
    @State private var remindersHZValue: [HabitReminderHZValue] = []
    @State private var isSavingHZValue = false
    @State private var errorHZValue: String?
    @State private var showDeleteConfirmHZValue = false
    @State private var didLoadHZValue = false

    private var editingHZValue: HabitHZRecord? {
        guard let habitIDHZValue else { return nil }
        return storeHZValue.snapshotHZValue.habitHZRecords.first { $0.habitHZID == habitIDHZValue }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if editingHZValue == nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("从预设开始")
                            .font(.hzHeadline)
                            .foregroundStyle(HZTheme.primaryHZText)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 82), spacing: 9)], spacing: 9) {
                            ForEach(HabitPresetsHZ.allHZ) { presetHZValue in
                                Button {
                                    nameHZValue = presetHZValue.nameHZValue
                                    symbolHZValue = presetHZValue.symbolHZValue
                                    colorHZValue = presetHZValue.colorHZValue
                                } label: {
                                    VStack(spacing: 5) {
                                        Image(systemName: presetHZValue.symbolHZValue)
                                            .font(.system(size: 20))
                                            .foregroundStyle(HZTheme.habitColorHZ(presetHZValue.colorHZValue))
                                        Text(presetHZValue.nameHZValue)
                                            .font(.hzCaption2)
                                            .foregroundStyle(HZTheme.primaryHZText)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(nameHZValue == presetHZValue.nameHZValue ? HZTheme.habitColorHZ(presetHZValue.colorHZValue).opacity(0.18) : HZTheme.cardHZBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                HZCardHZ {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("名称")
                            .font(.hzCaption.weight(.semibold))
                            .foregroundStyle(HZTheme.secondaryHZText)
                        TextField("例如：游泳", text: $nameHZValue)
                            .font(.hzBody)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(HZTheme.placeholderHZSurface.opacity(0.6))
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        HStack(spacing: 8) {
                            ForEach(HabitColorHZ.allCases, id: \.self) { habitColorHZValue in
                                Button {
                                    colorHZValue = habitColorHZValue
                                } label: {
                                    Circle()
                                        .fill(HZTheme.habitColorHZ(habitColorHZValue))
                                        .frame(width: 30, height: 30)
                                        .overlay(
                                            Circle().stroke(Color.white, lineWidth: colorHZValue == habitColorHZValue ? 2.5 : 0)
                                        )
                                        .overlay(
                                            Circle().stroke(HZTheme.secondaryHZSurface, lineWidth: colorHZValue == habitColorHZValue ? 0 : 1)
                                        )
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(habitColorHZValue.displayHZName)
                            }
                            Spacer()
                            Text(colorHZValue.displayHZName)
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                    }
                }
                HZCardHZ {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("开始日期")
                            .font(.hzHeadline)
                            .foregroundStyle(HZTheme.primaryHZText)
                        DatePicker("", selection: $startDateHZValue, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                    }
                }
                HZCardHZ {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("重复")
                            .font(.hzHeadline)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Picker("重复", selection: $isWeeklyHZValue) {
                            Text("每周").tag(true)
                            Text("每月").tag(false)
                        }
                        .pickerStyle(.segmented)
                        if isWeeklyHZValue {
                            HStack(spacing: 6) {
                                ForEach(0..<7, id: \.self) { indexHZValue in
                                    Button {
                                        weekdaysHZValue[indexHZValue].toggle()
                                    } label: {
                                        Text(["一", "二", "三", "四", "五", "六", "日"][indexHZValue])
                                            .font(.hzCaption.weight(.semibold))
                                            .foregroundStyle(weekdaysHZValue[indexHZValue] ? .white : HZTheme.secondaryHZText)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 34)
                                            .background(weekdaysHZValue[indexHZValue] ? HZTheme.heartHZRed : HZTheme.placeholderHZSurface)
                                            .clipShape(Circle())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        } else {
                            Text("每月与开始日期同一天提醒。")
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                    }
                }
                HZCardHZ {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("提醒")
                                .font(.hzHeadline)
                                .foregroundStyle(HZTheme.primaryHZText)
                            Spacer()
                            Button {
                                addReminderHZ()
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(HZTheme.accentHZRed)
                            }
                            .accessibilityIdentifier("addReminder")
                        }
                        if remindersHZValue.isEmpty {
                            Text("还没有提醒。添加一个每日提醒，帮助你坚持习惯。")
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                        ForEach($remindersHZValue) { $reminderHZValue in
                            HStack(spacing: 10) {
                                DatePicker(
                                    "",
                                    selection: Binding(
                                        get: {
                                            Calendar.current.date(from: DateComponents(hour: reminderHZValue.reminderHZHour, minute: reminderHZValue.reminderHZMinute)) ?? Date()
                                        },
                                        set: { newDateHZValue in
                                            let componentsHZValue = Calendar.current.dateComponents([.hour, .minute], from: newDateHZValue)
                                            reminderHZValue.reminderHZHour = componentsHZValue.hour ?? 8
                                            reminderHZValue.reminderHZMinute = componentsHZValue.minute ?? 0
                                        }
                                    ),
                                    displayedComponents: .hourAndMinute
                                )
                                .labelsHidden()
                                Toggle("", isOn: $reminderHZValue.reminderHZEnabled)
                                    .labelsHidden()
                                    .tint(HZTheme.accentHZRed)
                                Button {
                                    remindersHZValue.removeAll { $0.reminderHZID == reminderHZValue.reminderHZID }
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.system(size: 13))
                                        .foregroundStyle(HZTheme.secondaryHZText)
                                }
                            }
                        }
                    }
                }
                Button {
                    saveHZ()
                } label: {
                    if isSavingHZValue { ProgressView().tint(.white) } else { Text(editingHZValue == nil ? "创建习惯" : "保存") }
                }
                .buttonStyle(HZPrimaryButtonStyle())
                .disabled(isSavingHZValue || nameHZValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityIdentifier("saveHabit")
                if editingHZValue != nil {
                    Button(role: .destructive) {
                        showDeleteConfirmHZValue = true
                    } label: {
                        Text("删除习惯")
                            .font(.hzSubheadline.weight(.semibold))
                            .foregroundStyle(HZTheme.heartHZRed)
                            .frame(maxWidth: .infinity)
                    }
                }
                if let errorHZValue {
                    Text(errorHZValue)
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.heartHZRed)
                }
            }
            .padding(18)
            .padding(.bottom, 24)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle(editingHZValue == nil ? "新建习惯" : "编辑习惯")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { loadHZ() }
        .confirmationDialog("删除这个习惯？", isPresented: $showDeleteConfirmHZValue, titleVisibility: .visible) {
            Button("删除", role: .destructive) { deleteHZ() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("删除后打卡记录也会一并移除。")
        }
        .accessibilityIdentifier("habitEditorScreen")
    }

    private func loadHZ() {
        guard !didLoadHZValue else { return }
        didLoadHZValue = true
        guard let editingHZValue else {
            startDateHZValue = Calendar.current.startOfDay(for: Date())
            return
        }
        nameHZValue = editingHZValue.habitHZName
        symbolHZValue = editingHZValue.habitHZSymbol
        colorHZValue = editingHZValue.habitHZColor
        startDateHZValue = editingHZValue.habitHZStartDate
        isWeeklyHZValue = editingHZValue.habitHZRepeat.repeatHZWeekly
        weekdaysHZValue = editingHZValue.habitHZRepeat.repeatHZWeekdays
        remindersHZValue = editingHZValue.habitHZReminders
    }

    private func addReminderHZ() {
        Task {
            let grantedHZValue = await notificationHZValue.requestAuthorizationHZ()
            if !grantedHZValue && notificationHZValue.permissionDeniedHZ {
                errorHZValue = "通知权限未开启，提醒可能无法送达。可以到系统设置中开启。"
            }
        }
        remindersHZValue.append(HabitReminderHZValue(reminderHZID: UUID(), reminderHZHour: 8, reminderHZMinute: 0, reminderHZEnabled: true))
    }

    private func saveHZ() {
        guard !isSavingHZValue else { return }
        isSavingHZValue = true
        let habitHZValue = HabitHZRecord(
            habitHZID: editingHZValue?.habitHZID ?? UUID(),
            habitHZName: nameHZValue.trimmingCharacters(in: .whitespacesAndNewlines),
            habitHZCreatedDate: editingHZValue?.habitHZCreatedDate ?? Date(),
            habitHZStartDate: Calendar.current.startOfDay(for: startDateHZValue),
            habitHZColor: colorHZValue,
            habitHZSymbol: symbolHZValue,
            habitHZReminders: remindersHZValue,
            habitHZRepeat: HabitRepeatHZValue(repeatHZWeekly: isWeeklyHZValue, repeatHZWeekdays: weekdaysHZValue),
            habitHZNotificationRequestID: editingHZValue?.habitHZNotificationRequestID ?? "habit-\(UUID().uuidString)"
        )
        Task {
            defer { isSavingHZValue = false }
            do {
                _ = try await storeHZValue.applyHZ(.saveHabitHZRecord(habitHZValue))
                await notificationHZValue.scheduleHabitRemindersHZ(habitHZValue: habitHZValue)
                dismissHZValue()
            } catch {
                errorHZValue = error.localizedDescription
            }
        }
    }

    private func deleteHZ() {
        guard let editingHZValue else { return }
        Task {
            await storeHZValue.applyQuietlyHZ(.deleteHabitHZRecord(editingHZValue.habitHZID))
            notificationHZValue.removeHabitRemindersHZ(habitHZValue: editingHZValue)
            dismissHZValue()
        }
    }
}
