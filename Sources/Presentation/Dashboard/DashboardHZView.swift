// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI
import Charts

struct DashboardHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var paywallHZValue: PaywallHZCoordinator

    let onMeasureHZValue: () -> Void
    let onOpenSettingsHZValue: () -> Void
    let onOpenMessagesHZValue: () -> Void
    let onNavigateHZValue: (HZRoute) -> Void

    @State private var chartGranularityHZValue: ChartGranularityHZ = .weekHZGranularity

    private var latestHZValue: MeasurementHZRecord? { storeHZValue.latestMeasurementHZValue }
    private var recordsHZValue: [MeasurementHZRecord] { storeHZValue.snapshotHZValue.measurementHZActiveRecords }
    private var profileHZValue: ProfileHZValue { storeHZValue.profileHZValue }
    private var isPremiumHZValue: Bool { storeHZValue.isPremiumHZValue }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                headerHZ
                heroSectionHZ
                achievementCardHZ
                premiumBannerHZ
                todaySectionHZ
                premiumFeaturesSectionHZ
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 26)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .accessibilityIdentifier("dashboardScreen")
    }

    private var headerHZ: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("脉迹")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(HZTheme.primaryHZText)
                Text("\(HZFormatHZ.fullDateHZ(Date())) · \(HZFormatHZ.weekdayHZ(Date()))")
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
            Spacer()
            Button {
                paywallHZValue.presentHZ(.heartRateHZPosition)
            } label: {
                Image(systemName: "crown.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(HZTheme.accentHZOrange)
                    .frame(width: 38, height: 38)
                    .background(HZTheme.cardHZBackground)
                    .clipShape(Circle())
            }
            .accessibilityIdentifier("openPremium")
            Button {
                onOpenMessagesHZValue()
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "envelope.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(HZTheme.accentHZBlue)
                        .frame(width: 38, height: 38)
                        .background(HZTheme.cardHZBackground)
                        .clipShape(Circle())
                    if !storeHZValue.snapshotHZValue.inAppMessageHZRecords.isEmpty {
                        Circle()
                            .fill(HZTheme.heartHZRed)
                            .frame(width: 9, height: 9)
                            .offset(x: -2, y: 2)
                    }
                }
            }
            .accessibilityIdentifier("openMessages")
            Button {
                onOpenSettingsHZValue()
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(HZTheme.primaryHZText)
                    .frame(width: 38, height: 38)
                    .background(HZTheme.cardHZBackground)
                    .clipShape(Circle())
            }
            .accessibilityIdentifier("openSettings")
        }
    }

    @ViewBuilder
    private var heroSectionHZ: some View {
        if let latestHZValue {
            Button(action: onMeasureHZValue) {
                HZCardHZ(paddingHZValue: 18) {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("最近一次测量")
                                    .font(.hzCaption)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                                HStack(alignment: .firstTextBaseline, spacing: 6) {
                                    Text(HealthMetricsHZEngine.formattedHZ(valueHZValue: latestHZValue.measurementHZPulse, metricHZValue: .pulseHZMetric))
                                        .font(.system(size: 52, weight: .bold, design: .rounded).monospacedDigit())
                                        .foregroundStyle(HZTheme.primaryHZText)
                                    Text("bpm")
                                        .font(.hzSubheadline)
                                        .foregroundStyle(HZTheme.secondaryHZText)
                                }
                                Text(HZFormatHZ.dateTimeHZ(latestHZValue.measurementHZDate))
                                    .font(.hzFootnote)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                            }
                            Spacer()
                            VStack(spacing: 5) {
                                gradeBadgeHZ(metricHZValue: .pulseHZMetric, measurementHZValue: latestHZValue)
                                Text(latestHZValue.measurementHZMode.displayHZTitle)
                                    .font(.hzCaption2)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                            }
                        }
                        HStack(spacing: 10) {
                            valueChipHZ(titleHZValue: "HRV", valueHZValue: HealthMetricsHZEngine.formattedHZ(valueHZValue: latestHZValue.measurementHZHRV, metricHZValue: .hrvHZMetric), unitHZValue: "ms")
                            valueChipHZ(titleHZValue: "压力", valueHZValue: HealthMetricsHZEngine.formattedHZ(valueHZValue: latestHZValue.measurementHStressLevel, metricHZValue: .stressHZMetric), unitHZValue: "分")
                            valueChipHZ(titleHZValue: "评分", valueHZValue: profileHZValue.profileHZIsComplete ? HealthMetricsHZEngine.formattedHZ(valueHZValue: latestHZValue.measurementHHeartScore, metricHZValue: .heartScoreHZMetric) : "——", unitHZValue: "分")
                        }
                        HStack {
                            Label("再次测量", systemImage: "waveform.path.ecg")
                                .font(.hzSubheadline.weight(.semibold))
                                .foregroundStyle(HZTheme.heartHZRed)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(HZTheme.tertiaryHZText)
                        }
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("heroMeasurementCard")

            if !profileHZValue.profileHZIsComplete {
                HStack(spacing: 10) {
                    Image(systemName: "person.crop.circle.badge.exclamationmark")
                        .foregroundStyle(HZTheme.accentHZOrange)
                    Text("完善个人资料后，能量与心脏评分才会更准确。")
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.secondaryHZText)
                    Spacer()
                    Button("去完善") { onOpenSettingsHZValue() }
                        .font(.hzFootnote.weight(.semibold))
                        .foregroundStyle(HZTheme.accentHZRed)
                }
                .padding(12)
                .background(HZTheme.cardHZBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            heartChartCardHZ
        } else {
            firstUseCardHZ
            emptyHeartCardHZ
        }
    }

    private var firstUseCardHZ: some View {
        Button(action: onMeasureHZValue) {
            ZStack(alignment: .leading) {
                LinearGradient(
                    colors: [HZTheme.backgroundHZBlue, HZTheme.accentHZRed.opacity(0.85)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("开始第一次测量")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("用指尖记录心率，开始了解你的健康趋势。")
                            .font(.hzSubheadline)
                            .foregroundStyle(.white.opacity(0.88))
                            .fixedSize(horizontal: false, vertical: true)
                        Text("按住摄像头 25 秒")
                            .font(.hzFootnote.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.white.opacity(0.2))
                            .clipShape(Capsule())
                    }
                    Spacer()
                    HeartPulseIllustrationHZ()
                }
                .padding(20)
            }
            .frame(minHeight: 150)
            .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("firstMeasurementCard")
    }

    private var emptyHeartCardHZ: some View {
        HZCardHZ {
            HStack(spacing: 12) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 22))
                    .foregroundStyle(HZTheme.tertiaryHZText)
                VStack(alignment: .leading, spacing: 2) {
                    Text("暂无心率数据")
                        .font(.hzSubheadline.weight(.semibold))
                        .foregroundStyle(HZTheme.primaryHZText)
                    Text("测量后会在这里显示趋势。")
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
                Spacer()
            }
        }
    }

    private var heartChartCardHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("心率趋势", systemImage: "heart.text.square.fill")
                        .font(.hzHeadline)
                        .foregroundStyle(HZTheme.primaryHZText)
                    Spacer()
                    Picker("粒度", selection: $chartGranularityHZValue) {
                        ForEach(ChartGranularityHZ.allCases, id: \.self) { granularityHZValue in
                            Text(granularityHZValue.displayHZName).tag(granularityHZValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 150)
                }
                if chartPointsHZ.isEmpty {
                    Text("暂无数据")
                        .font(.hzSubheadline)
                        .foregroundStyle(HZTheme.secondaryHZText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 140)
                } else {
                    Chart(chartPointsHZ) { pointHZValue in
                        AreaMark(
                            x: .value("日期", pointHZValue.dateHZValue),
                            yStart: .value("最低", chartDomainHZ.lowerBound),
                            yEnd: .value("心率", pointHZValue.valueHZValue)
                        )
                        .foregroundStyle(LinearGradient(colors: [HZTheme.heartHZRed.opacity(0.28), HZTheme.heartHZRed.opacity(0.02)], startPoint: .top, endPoint: .bottom))
                        LineMark(
                            x: .value("日期", pointHZValue.dateHZValue),
                            y: .value("心率", pointHZValue.valueHZValue)
                        )
                        .foregroundStyle(HZTheme.heartHZRed)
                        .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                        .interpolationMethod(.catmullRom)
                    }
                    .chartYScale(domain: chartDomainHZ)
                    .chartXAxis(.hidden)
                    .chartYAxis {
                        AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { valueHZValue in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                                .foregroundStyle(HZTheme.secondaryHZSurface)
                            AxisValueLabel {
                                if let numberHZValue = valueHZValue.as(Double.self) {
                                    Text("\(Int(numberHZValue))")
                                        .font(.hzCaption2)
                                        .foregroundStyle(HZTheme.tertiaryHZText)
                                }
                            }
                        }
                    }
                    .frame(height: 150)
                }
            }
        }
    }

    private var chartPointsHZ: [ChartPointHZ] {
        let calendarHZValue = Calendar.current
        let nowHZValue = Date()
        let filteredHZValue: [MeasurementHZRecord]
        switch chartGranularityHZValue {
        case .dayHZGranularity:
            filteredHZValue = recordsHZValue.filter { calendarHZValue.isDate($0.measurementHZDate, inSameDayAs: nowHZValue) }
        case .weekHZGranularity:
            filteredHZValue = recordsHZValue.filter { $0.measurementHZDate >= calendarHZValue.date(byAdding: .day, value: -7, to: nowHZValue) ?? nowHZValue }
        case .monthHZGranularity:
            filteredHZValue = recordsHZValue.filter { $0.measurementHZDate >= calendarHZValue.date(byAdding: .day, value: -30, to: nowHZValue) ?? nowHZValue }
        }
        let sortedHZValue = filteredHZValue.sorted { $0.measurementHZDate < $1.measurementHZDate }
        if chartGranularityHZValue == .dayHZGranularity {
            return sortedHZValue.map { ChartPointHZ(dateHZValue: $0.measurementHZDate, valueHZValue: $0.measurementHZPulse) }
        }
        let groupedHZValue = Dictionary(grouping: sortedHZValue) { recordHZValue in
            calendarHZValue.startOfDay(for: recordHZValue.measurementHZDate)
        }
        return groupedHZValue.keys.sorted().map { dayHZValue in
            let valuesHZValue = groupedHZValue[dayHZValue] ?? []
            let averageHZValue = valuesHZValue.map(\.measurementHZPulse).reduce(0, +) / Double(max(valuesHZValue.count, 1))
            return ChartPointHZ(dateHZValue: dayHZValue, valueHZValue: averageHZValue)
        }
    }

    private var chartDomainHZ: ClosedRange<Double> {
        let valuesHZValue = chartPointsHZ.map(\.valueHZValue)
        guard let minHZValue = valuesHZValue.min(), let maxHZValue = valuesHZValue.max() else { return 40...120 }
        return max(30, minHZValue - 12)...min(220, maxHZValue + 12)
    }

    private var achievementCardHZ: some View {
        Button {
            onNavigateHZValue(.achievementsHZRoute)
        } label: {
            HZCardHZ {
                HStack(spacing: 14) {
                    AchievementBadgeHZ(
                        thresholdHZValue: AchievementHZEngine.nextAchievementHZ(totalHZCount: storeHZValue.snapshotHZValue.measurementHZTotalCount) ?? 80,
                        sizeHZValue: 58
                    )
                    VStack(alignment: .leading, spacing: 3) {
                        Text("下一个成就")
                            .font(.hzCaption)
                            .foregroundStyle(HZTheme.secondaryHZText)
                        if let nextHZValue = AchievementHZEngine.nextAchievementHZ(totalHZCount: storeHZValue.snapshotHZValue.measurementHZTotalCount) {
                            Text("完成 \(nextHZValue) 次测量解锁")
                                .font(.hzSubheadline.weight(.semibold))
                                .foregroundStyle(HZTheme.primaryHZText)
                        } else {
                            Text("你已完成全部成就")
                                .font(.hzSubheadline.weight(.semibold))
                                .foregroundStyle(HZTheme.primaryHZText)
                        }
                        Text("已累计 \(storeHZValue.snapshotHZValue.measurementHZTotalCount) 次 · 连续 \(AchievementHZEngine.streakHZ(measurementDatesHZ: recordsHZValue.map(\.measurementHZDate))) 天")
                            .font(.hzFootnote)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(HZTheme.tertiaryHZText)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("achievementCard")
    }

    private var premiumBannerHZ: some View {
        Button {
            paywallHZValue.presentHZ(.heartRateHZPosition)
        } label: {
            ZStack(alignment: .leading) {
                LinearGradient(colors: [Color(red: 0.17, green: 0.19, blue: 0.36), Color(red: 0.40, green: 0.26, blue: 0.48)], startPoint: .topLeading, endPoint: .bottomTrailing)
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Image(systemName: "crown.fill")
                                .foregroundStyle(HZTheme.accentHZOrange)
                            Text(isPremiumHZValue ? "高级版已解锁" : "脉迹高级版")
                                .font(.hzHeadline)
                                .foregroundStyle(.white)
                        }
                        Text(isPremiumHZValue ? "无限测量 · 完整解读 · 全部计划" : "解锁无限次测量、完整指标解读与全部健康计划")
                            .font(.hzFootnote)
                            .foregroundStyle(.white.opacity(0.82))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    Text(isPremiumHZValue ? "查看" : "了解")
                        .font(.hzSubheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.white.opacity(0.18))
                        .clipShape(Capsule())
                }
                .padding(18)
            }
            .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("premiumBanner")
    }

    private var todaySectionHZ: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("今日")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(HZTheme.primaryHZText)
                Spacer()
                Text("今天")
                    .font(.hzCaption2.weight(.bold))
                    .tracking(1.4)
                    .foregroundStyle(HZTheme.tertiaryHZText)
            }
            if let latestHZValue {
                HStack(spacing: 12) {
                    stressEnergyCardHZ(measurementHZValue: latestHZValue)
                    systemInteractionCardHZ(measurementHZValue: latestHZValue)
                }
                HStack(spacing: 12) {
                    respiratoryCardHZ(measurementHZValue: latestHZValue)
                    dailyAdviceCardHZ
                }
                metricGridHZ(measurementHZValue: latestHZValue)
                HStack(spacing: 12) {
                    hrvHistoryCardHZ
                    oxygenHistoryCardHZ
                }
            } else {
                HZCardHZ {
                    HZEmptyStateHZ(
                        symbolHZValue: "waveform.path.ecg",
                        titleHZValue: "今天还没有测量",
                        messageHZValue: "完成一次测量后，这里会显示压力、能量、呼吸率与每日建议。",
                        actionTitleHZValue: "开始测量",
                        actionHZValue: onMeasureHZValue
                    )
                }
            }
        }
        .padding(.top, 2)
    }

    private func stressEnergyCardHZ(measurementHZValue: MeasurementHZRecord) -> some View {
        ZStack {
            HZCardHZ {
                VStack(alignment: .leading, spacing: 10) {
                    Text("压力与能量")
                        .font(.hzSubheadline.weight(.semibold))
                        .foregroundStyle(HZTheme.primaryHZText)
                    HStack(spacing: 10) {
                        miniRingHZ(
                            titleHZValue: "压力",
                            valueHZValue: measurementHZValue.measurementHStressLevel,
                            tintHZValue: HZTheme.accentHZOrange,
                            gradeHZValue: HealthMetricsHZEngine.formattedHZ(valueHZValue: measurementHZValue.measurementHStressLevel, metricHZValue: .stressHZMetric)
                        )
                        miniRingHZ(
                            titleHZValue: "能量",
                            valueHZValue: measurementHZValue.measurementHEnergy,
                            tintHZValue: HZTheme.accentHZGreen,
                            gradeHZValue: profileHZValue.profileHZIsComplete ? HealthMetricsHZEngine.formattedHZ(valueHZValue: measurementHZValue.measurementHEnergy, metricHZValue: .energyHZMetric) : "——"
                        )
                    }
                }
            }
            if !isPremiumHZValue {
                HZLockedOverlayHZ(messageHZValue: "高级版解锁") {
                    paywallHZValue.presentHZ(.heartRateHZPosition)
                }
            }
        }
        .accessibilityIdentifier("stressEnergyCard")
    }

    private func miniRingHZ(titleHZValue: String, valueHZValue: Double, tintHZValue: Color, gradeHZValue: String) -> some View {
        VStack(spacing: 5) {
            ZStack {
                HZProgressRingHZ(progressHZValue: min(max(valueHZValue / 100, 0), 1), lineWidthHZValue: 7, tintHZValue: tintHZValue)
                    .frame(width: 62, height: 62)
                Text("\(Int(valueHZValue))")
                    .font(.system(size: 17, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(HZTheme.primaryHZText)
            }
            Text(titleHZValue)
                .font(.hzCaption)
                .foregroundStyle(HZTheme.secondaryHZText)
            Text(gradeHZValue)
                .font(.hzCaption2)
                .foregroundStyle(HZTheme.secondaryHZText)
        }
        .frame(maxWidth: .infinity)
    }

    private func systemInteractionCardHZ(measurementHZValue: MeasurementHZRecord) -> some View {
        Button {
            openMetricHZ(.systemHZMetric)
        } label: {
            HZCardHZ {
                VStack(alignment: .leading, spacing: 10) {
                    Text("系统互动")
                        .font(.hzSubheadline.weight(.semibold))
                        .foregroundStyle(HZTheme.primaryHZText)
                    GeometryReader { proxyHZValue in
                        HStack(spacing: 2) {
                            segmentHZ(widthHZValue: proxyHZValue.size.width * measurementHZValue.measurementHLF / 100, colorHZValue: HZTheme.heartHZRed)
                            segmentHZ(widthHZValue: proxyHZValue.size.width * measurementHZValue.measurementHHF / 100, colorHZValue: HZTheme.accentHZBlue)
                            segmentHZ(widthHZValue: proxyHZValue.size.width * measurementHZValue.measurementHVLF / 100, colorHZValue: HZTheme.accentHZGreen)
                        }
                    }
                    .frame(height: 12)
                    .clipShape(Capsule())
                    HStack {
                        legendHZ(titleHZValue: "HF \(Int(measurementHZValue.measurementHHF))%", colorHZValue: HZTheme.accentHZBlue)
                        legendHZ(titleHZValue: "LF \(Int(measurementHZValue.measurementHLF))%", colorHZValue: HZTheme.heartHZRed)
                        legendHZ(titleHZValue: "VLF \(Int(measurementHZValue.measurementHVLF))%", colorHZValue: HZTheme.accentHZGreen)
                    }
                    Text(HealthMetricsHZEngine.formattedHZ(valueHZValue: measurementHZValue.measurementHSDNN, metricHZValue: .sdnnHZMetric) + " ms SDNN")
                        .font(.hzCaption2)
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("systemInteractionCard")
    }

    private func segmentHZ(widthHZValue: CGFloat, colorHZValue: Color) -> some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(colorHZValue)
            .frame(width: max(widthHZValue, 0))
    }

    private func legendHZ(titleHZValue: String, colorHZValue: Color) -> some View {
        HStack(spacing: 4) {
            Circle().fill(colorHZValue).frame(width: 6, height: 6)
            Text(titleHZValue).font(.hzCaption2).foregroundStyle(HZTheme.secondaryHZText)
        }
    }

    private func respiratoryCardHZ(measurementHZValue: MeasurementHZRecord) -> some View {
        Button {
            openMetricHZ(.respiratoryHZMetric)
        } label: {
            HZCardHZ {
                VStack(alignment: .leading, spacing: 8) {
                    Label("呼吸率", systemImage: "lungs.fill")
                        .font(.hzSubheadline.weight(.semibold))
                        .foregroundStyle(HZTheme.primaryHZText)
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(HealthMetricsHZEngine.formattedHZ(valueHZValue: measurementHZValue.measurementHRespiratoryRate, metricHZValue: .respiratoryHZMetric))
                            .font(.system(size: 30, weight: .bold, design: .rounded).monospacedDigit())
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text("次/分")
                            .font(.hzCaption)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                    ProgressView(value: min(max(measurementHZValue.measurementHRespiratoryRate / 40, 0), 1))
                        .tint(HZTheme.accentHZGreen)
                    Text("正常范围 8–22 次/分")
                        .font(.hzCaption2)
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("respiratoryCard")
    }

    private var dailyAdviceCardHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 8) {
                Label("每日建议", systemImage: "heart.text.square.fill")
                    .font(.hzSubheadline.weight(.semibold))
                    .foregroundStyle(HZTheme.primaryHZText)
                let dayHZValue = Calendar.current.component(.day, from: Date())
                Text(ContentHZRepository.dailyAdviceHZ.isEmpty ? "今天也要好好照顾自己。" : ContentHZRepository.dailyAdviceHZ[(dayHZValue - 1) % max(ContentHZRepository.dailyAdviceHZ.count, 1)])
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .lineLimit(6)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityIdentifier("dailyAdviceCard")
    }

    private func metricGridHZ(measurementHZValue: MeasurementHZRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("健康指标")
                    .font(.hzSubheadline.weight(.semibold))
                    .foregroundStyle(HZTheme.primaryHZText)
                Spacer()
                Text("点击查看详情")
                    .font(.hzCaption2)
                    .foregroundStyle(HZTheme.tertiaryHZText)
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach([MetricHZ.sdnnHZMetric, .rmssdHZMetric, .pnn50HZMetric, .covHZMetric], id: \.self) { metricHZValue in
                    metricCellHZ(metricHZValue: metricHZValue, measurementHZValue: measurementHZValue)
                }
            }
        }
    }

    private func metricCellHZ(metricHZValue: MetricHZ, measurementHZValue: MeasurementHZRecord) -> some View {
        Button {
            openMetricHZ(metricHZValue)
        } label: {
            HZCardHZ(paddingHZValue: 13) {
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Text(metricHZValue.displayHZName)
                            .font(.hzCaption.weight(.semibold))
                            .foregroundStyle(HZTheme.secondaryHZText)
                        Spacer()
                        Image(systemName: metricHZValue.displayHSymbol)
                            .font(.system(size: 13))
                            .foregroundStyle(HZTheme.accentHZRed)
                    }
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text(HealthMetricsHZEngine.formattedHZ(valueHZValue: HealthMetricsHZEngine.valueHZ(metricHZValue: metricHZValue, measurementHZValue: measurementHZValue), metricHZValue: metricHZValue))
                            .font(.system(size: 22, weight: .bold, design: .rounded).monospacedDigit())
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text(metricHZValue.unitHZName)
                            .font(.hzCaption2)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                    gradeBadgeHZ(metricHZValue: metricHZValue, measurementHZValue: measurementHZValue)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var hrvHistoryCardHZ: some View {
        historyChartCardHZ(titleHZValue: "HRV 历史", metricHZValue: .hrvHZMetric, tintHZValue: HZTheme.accentHZGreen)
    }

    private var oxygenHistoryCardHZ: some View {
        historyChartCardHZ(titleHZValue: "血氧历史", metricHZValue: .oxygenHZMetric, tintHZValue: HZTheme.accentHZBlue)
    }

    private func historyChartCardHZ(titleHZValue: String, metricHZValue: MetricHZ, tintHZValue: Color) -> some View {
        Button {
            openMetricHZ(metricHZValue)
        } label: {
            ZStack {
                HZCardHZ(paddingHZValue: 13) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(titleHZValue)
                            .font(.hzSubheadline.weight(.semibold))
                            .foregroundStyle(HZTheme.primaryHZText)
                        let pointsHZValue = historyPointsHZ(metricHZValue: metricHZValue)
                        if pointsHZValue.isEmpty {
                            Text("暂无数据")
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.secondaryHZText)
                                .frame(maxWidth: .infinity)
                                .frame(height: 64)
                        } else {
                            Chart(Array(pointsHZValue.enumerated()), id: \.offset) { pairHZValue in
                                LineMark(x: .value("序", pairHZValue.offset), y: .value("值", pairHZValue.element))
                                    .foregroundStyle(tintHZValue)
                                    .interpolationMethod(.catmullRom)
                                PointMark(x: .value("序", pairHZValue.offset), y: .value("值", pairHZValue.element))
                                    .foregroundStyle(tintHZValue)
                                    .symbolSize(12)
                            }
                            .chartXAxis(.hidden)
                            .chartYAxis(.hidden)
                            .frame(height: 64)
                        }
                        Text(metricHZValue.displayHZName)
                            .font(.hzCaption2)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                }
                if !isPremiumHZValue {
                    HZLockedOverlayHZ(messageHZValue: "高级版解锁历史图表") {
                        paywallHZValue.presentHZ(.heartRateHZPosition)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func historyPointsHZ(metricHZValue: MetricHZ) -> [Double] {
        recordsHZValue.prefix(8).compactMap { recordHZValue in
            HealthMetricsHZEngine.valueHZ(metricHZValue: metricHZValue, measurementHZValue: recordHZValue)
        }.reversed()
    }

    private var premiumFeaturesSectionHZ: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("更多")
                    .font(.hzTitle3)
                    .foregroundStyle(HZTheme.primaryHZText)
                Spacer()
                HZBadgeHZ(textHZValue: "高级版", colorHZValue: HZTheme.accentHZOrange)
            }
            HStack(spacing: 12) {
                healthKitInfoCardHZ(
                    titleHZValue: "睡眠",
                    valueHZValue: storeHZValue.snapshotHZValue.healthKitHZValue.healthKitHZSleepHours.map { String(format: "%.1f 小时", $0) } ?? "未同步",
                    symbolHZValue: "moon.zzz.fill",
                    tintHZValue: HZTheme.accentHZBlue
                )
                healthKitInfoCardHZ(
                    titleHZValue: "活动",
                    valueHZValue: storeHZValue.snapshotHZValue.healthKitHZValue.healthKitHZSteps.map { String(format: "%.0f 步", $0) } ?? "未同步",
                    symbolHZValue: "figure.walk",
                    tintHZValue: HZTheme.accentHZGreen
                )
            }
            Button {
                paywallHZValue.presentHZ(.winbackHZPosition)
            } label: {
                HWrapperPremiumBenefitsHZ(isPremiumHZValue: isPremiumHZValue)
            }
            .buttonStyle(.plain)
        }
    }

    private func healthKitInfoCardHZ(titleHZValue: String, valueHZValue: String, symbolHZValue: String, tintHZValue: Color) -> some View {
        HZCardHZ(paddingHZValue: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: symbolHZValue)
                    .font(.system(size: 18))
                    .foregroundStyle(tintHZValue)
                Text(titleHZValue)
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
                Text(valueHZValue)
                    .font(.hzSubheadline.weight(.semibold))
                    .foregroundStyle(HZTheme.primaryHZText)
            }
        }
    }

    private func valueChipHZ(titleHZValue: String, valueHZValue: String, unitHZValue: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(titleHZValue)
                .font(.hzCaption2)
                .foregroundStyle(HZTheme.secondaryHZText)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(valueHZValue)
                    .font(.hzBody.weight(.bold).monospacedDigit())
                    .foregroundStyle(HZTheme.primaryHZText)
                Text(unitHZValue)
                    .font(.hzCaption2)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(HZTheme.placeholderHZSurface.opacity(0.65))
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
    }

    private func gradeBadgeHZ(metricHZValue: MetricHZ, measurementHZValue: MeasurementHZRecord) -> some View {
        let gradeHZValue: GradeHZResult? = metricHZValue == .bloodPressureHZMetric
            ? nil
            : GradeHZEngine.gradeHZ(metricHZValue: metricHZValue, measurementHZValue: measurementHZValue, profileHZValue: profileHZValue)
        let textHZValue = gradeHZValue.map { TierCopyHZ.copyHZ(tierHZValue: $0.gradeHZTier, metricHZValue: metricHZValue) } ?? "需要资料"
        let isNormalHZValue = gradeHZValue?.gradeHZTier.isPositiveHZ ?? false
        return Text(textHZValue)
            .font(.hzCaption2.weight(.semibold))
            .foregroundStyle(isNormalHZValue ? HZTheme.accentHZGreen : HZTheme.accentHZOrange)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background((isNormalHZValue ? HZTheme.accentHZGreen : HZTheme.accentHZOrange).opacity(0.12))
            .clipShape(Capsule())
    }

    private func openMetricHZ(_ metricHZValue: MetricHZ) {
        if metricHZValue.metricHZIsPremium && !isPremiumHZValue {
            paywallHZValue.presentHZ(.heartRateHZPosition)
        } else {
            onNavigateHZValue(.metricDetailHZRoute(metricHZValue, latestHZValue?.measurementHZID))
        }
    }
}

private struct HWrapperPremiumBenefitsHZ: View {
    let isPremiumHZValue: Bool

    var body: some View {
        HZCardHZ {
            HStack(spacing: 12) {
                Image(systemName: isPremiumHZValue ? "checkmark.seal.fill" : "sparkles")
                    .font(.system(size: 22))
                    .foregroundStyle(HZTheme.accentHZOrange)
                VStack(alignment: .leading, spacing: 2) {
                    Text(isPremiumHZValue ? "高级版权益已生效" : "解锁全部高级功能")
                        .font(.hzSubheadline.weight(.semibold))
                        .foregroundStyle(HZTheme.primaryHZText)
                    Text("无限测量 · 全部指标 · 饮食与自爱计划")
                        .font(.hzCaption)
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(HZTheme.tertiaryHZText)
            }
        }
    }
}

private struct HeartPulseIllustrationHZ: View {
    @State private var beatHZValue = false

    var body: some View {
        ZStack {
            Circle()
                .fill(.white.opacity(0.16))
                .frame(width: 110, height: 110)
            Image(systemName: "heart.fill")
                .font(.system(size: 54))
                .foregroundStyle(.white)
                .scaleEffect(beatHZValue ? 1.08 : 0.94)
                .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: beatHZValue)
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))
                .offset(y: 37)
        }
        .onAppear { beatHZValue = true }
    }
}

enum ChartGranularityHZ: String, CaseIterable {
    case dayHZGranularity
    case weekHZGranularity
    case monthHZGranularity

    var displayHZName: String {
        switch self {
        case .dayHZGranularity: "日"
        case .weekHZGranularity: "周"
        case .monthHZGranularity: "月"
        }
    }
}

struct ChartPointHZ: Identifiable {
    let dateHZValue: Date
    let valueHZValue: Double
    var id: Date { dateHZValue }
}
