// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct ResultSummaryHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var paywallHZValue: PaywallHZCoordinator

    let measurementHZValue: MeasurementHZRecord
    let onContinueHZValue: () -> Void
    let onAddDataHZValue: () -> Void
    let onManualDataHZValue: () -> Void
    let onMetricHZValue: (MetricHZ) -> Void

    private var profileHZValue: ProfileHZValue { storeHZValue.profileHZValue }
    private var isPremiumHZValue: Bool { storeHZValue.isPremiumHZValue }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(spacing: 16) {
                    summaryHeaderHZ
                    heartTripleCardHZ
                    stressEnergySummaryCardHZ
                    fourMetricSectionHZ
                    secondaryMetricSectionHZ
                    actionButtonsHZ
                }
                .padding(.horizontal, 18)
                .padding(.top, 6)
                .padding(.bottom, 110)
            }
            bottomContinueHZ
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .accessibilityIdentifier("resultSummaryScreen")
    }

    private var summaryHeaderHZ: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("测量结果")
                    .font(.hzTitle2)
                    .foregroundStyle(HZTheme.primaryHZText)
                Text("\(HZFormatHZ.dateTimeHZ(measurementHZValue.measurementHZDate)) · \(measurementHZValue.measurementHZMode.displayHZTitle)")
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
            Spacer()
            HZBadgeHZ(textHZValue: "本次测量", colorHZValue: HZTheme.accentHZGreen)
        }
    }

    private var heartTripleCardHZ: some View {
        HZCardHZ(paddingHZValue: 18) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("心率与变异性", systemImage: "heart.fill")
                        .font(.hzHeadline)
                        .foregroundStyle(HZTheme.primaryHZText)
                    Spacer()
                    gradePillHZ(metricHZValue: .pulseHZMetric)
                }
                HStack(alignment: .top, spacing: 8) {
                    metricBlockHZ(
                        titleHZValue: "心率",
                        displayHZValue: HealthMetricsHZEngine.formattedHZ(valueHZValue: measurementHZValue.measurementHZPulse, metricHZValue: .pulseHZMetric),
                        unitHZValue: "bpm",
                        colorHZValue: HZTheme.heartHZRed
                    )
                    Divider().frame(height: 52)
                    lockedMetricBlockHZ(
                        titleHZValue: "HRV",
                        displayHZValue: HealthMetricsHZEngine.formattedHZ(valueHZValue: measurementHZValue.measurementHZHRV, metricHZValue: .hrvHZMetric),
                        unitHZValue: "ms",
                        lockedHZValue: !isPremiumHZValue
                    )
                    Divider().frame(height: 52)
                    lockedMetricBlockHZ(
                        titleHZValue: "心脏评分",
                        displayHZValue: profileHZValue.profileHZIsComplete ? HealthMetricsHZEngine.formattedHZ(valueHZValue: measurementHZValue.measurementHHeartScore, metricHZValue: .heartScoreHZMetric) : "——",
                        unitHZValue: "分",
                        lockedHZValue: !isPremiumHZValue
                    )
                }
                Text("心率是基础指标；HRV 与心脏评分反映自主神经与整体状态。")
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
            .overlay(alignment: .topTrailing) {
                if !isPremiumHZValue {
                    Button {
                        paywallHZValue.presentHZ(.heartRateHZPosition)
                    } label: {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(HZTheme.accentHZOrange)
                    }
                    .padding(.top, 1)
                }
            }
        }
    }

    private var stressEnergySummaryCardHZ: some View {
        ZStack {
            HZCardHZ {
                VStack(alignment: .leading, spacing: 12) {
                    Text("压力与能量")
                        .font(.hzHeadline)
                        .foregroundStyle(HZTheme.primaryHZText)
                    HStack(spacing: 24) {
                        ringValueHZ(
                            titleHZValue: "压力",
                            valueHZValue: measurementHZValue.measurementHStressLevel,
                            tintHZValue: HZTheme.accentHZOrange
                        )
                        ringValueHZ(
                            titleHZValue: "能量",
                            valueHZValue: measurementHZValue.measurementHEnergy,
                            tintHZValue: HZTheme.accentHZGreen
                        )
                        VStack(alignment: .leading, spacing: 4) {
                            Text("压力反映当前紧张程度，能量综合睡眠、活动与身体数据。")
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.secondaryHZText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            if !isPremiumHZValue {
                HZLockedOverlayHZ(messageHZValue: "高级版解锁压力与能量") {
                    paywallHZValue.presentHZ(.heartRateHZPosition)
                }
            }
        }
    }

    private func ringValueHZ(titleHZValue: String, valueHZValue: Double, tintHZValue: Color) -> some View {
        VStack(spacing: 4) {
            ZStack {
                HZProgressRingHZ(progressHZValue: valueHZValue / 100, lineWidthHZValue: 8, tintHZValue: tintHZValue)
                    .frame(width: 74, height: 74)
                Text("\(Int(valueHZValue))")
                    .font(.system(size: 19, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(HZTheme.primaryHZText)
            }
            Text(titleHZValue)
                .font(.hzCaption)
                .foregroundStyle(HZTheme.secondaryHZText)
        }
    }

    private var fourMetricSectionHZ: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("变异性指标")
                .font(.hzSubheadline.weight(.semibold))
                .foregroundStyle(HZTheme.primaryHZText)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach([MetricHZ.sdnnHZMetric, .rmssdHZMetric, .pnn50HZMetric, .covHZMetric], id: \.self) { metricHZValue in
                    summarySingleMetricCardHZ(metricHZValue: metricHZValue)
                }
            }
        }
    }

    private var secondaryMetricSectionHZ: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("详细指标")
                .font(.hzSubheadline.weight(.semibold))
                .foregroundStyle(HZTheme.primaryHZText)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                summarySingleMetricCardHZ(metricHZValue: .respiratoryHZMetric)
                summarySystemInteractionCardHZ
                summarySingleMetricCardHZ(metricHZValue: .bloodPressureHZMetric)
                summarySingleMetricCardHZ(metricHZValue: .oxygenHZMetric)
            }
        }
    }

    private func summarySingleMetricCardHZ(metricHZValue: MetricHZ) -> some View {
        let availableHZValue = HealthMetricsHZEngine.metricAvailableHZ(
            metricHZValue: metricHZValue,
            profileHZValue: profileHZValue,
            measurementHZValue: measurementHZValue
        )
        let premiumLockedHZValue = metricHZValue.metricHZIsPremium && !isPremiumHZValue
        return Button {
            if premiumLockedHZValue {
                paywallHZValue.presentHZ(metricHZValue == .oxygenHZMetric ? .oximeterHZPosition : .bloodPressureHZPosition)
            } else if availableHZValue {
                onMetricHZValue(metricHZValue)
            }
        } label: {
            ZStack {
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
                        if premiumLockedHZValue {
                            HStack(spacing: 4) {
                                Image(systemName: "lock.fill").font(.system(size: 12))
                                Text("高级版").font(.hzCaption.weight(.semibold))
                            }
                            .foregroundStyle(HZTheme.secondaryHZText)
                            .frame(height: 30)
                        } else if availableHZValue {
                            HStack(alignment: .firstTextBaseline, spacing: 3) {
                                Text(metricDisplayValueHZ(metricHZValue: metricHZValue))
                                    .font(.system(size: 21, weight: .bold, design: .rounded).monospacedDigit())
                                    .foregroundStyle(HZTheme.primaryHZText)
                                Text(metricHZValue.unitHZName)
                                    .font(.hzCaption2)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                            }
                            .frame(height: 30, alignment: .leading)
                        } else {
                            Text("数据不足")
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.tertiaryHZText)
                                .frame(height: 30, alignment: .leading)
                        }
                        if !premiumLockedHZValue, availableHZValue {
                            gradePillHZ(metricHZValue: metricHZValue)
                        } else {
                            Text(" ")
                                .font(.hzCaption2)
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var summarySystemInteractionCardHZ: some View {
        Button {
            onMetricHZValue(.systemHZMetric)
        } label: {
            HZCardHZ(paddingHZValue: 13) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("系统互动")
                        .font(.hzCaption.weight(.semibold))
                        .foregroundStyle(HZTheme.secondaryHZText)
                    GeometryReader { proxyHZValue in
                        HStack(spacing: 1) {
                            Rectangle().fill(HZTheme.heartHZRed).frame(width: proxyHZValue.size.width * measurementHZValue.measurementHLF / 100)
                            Rectangle().fill(HZTheme.accentHZBlue).frame(width: proxyHZValue.size.width * measurementHZValue.measurementHHF / 100)
                            Rectangle().fill(HZTheme.accentHZGreen).frame(width: proxyHZValue.size.width * measurementHZValue.measurementHVLF / 100)
                        }
                    }
                    .frame(height: 9)
                    .clipShape(Capsule())
                    HStack {
                        Text("LF \(Int(measurementHZValue.measurementHLF))%")
                        Spacer()
                        Text("HF \(Int(measurementHZValue.measurementHHF))%")
                    }
                    .font(.hzCaption2)
                    .foregroundStyle(HZTheme.secondaryHZText)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var actionButtonsHZ: some View {
        HStack(spacing: 10) {
            Button {
                onAddDataHZValue()
            } label: {
                Label("添加心情与备注", systemImage: "face.smiling")
            }
            .buttonStyle(HZSecondaryButtonStyle())
            Button {
                onManualDataHZValue()
            } label: {
                Label("补录血压/血氧", systemImage: "plus.circle")
            }
            .buttonStyle(HZSecondaryButtonStyle())
        }
        .font(.hzFootnote.weight(.semibold))
    }

    private var bottomContinueHZ: some View {
        Button {
            onContinueHZValue()
        } label: {
            Text("继续")
        }
        .buttonStyle(HZPrimaryButtonStyle())
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(HZTheme.pageHZBackground.opacity(0.98).ignoresSafeArea(edges: .bottom))
    }

    private func gradePillHZ(metricHZValue: MetricHZ) -> some View {
        let gradeHZValue = GradeHZEngine.gradeHZ(metricHZValue: metricHZValue, measurementHZValue: measurementHZValue, profileHZValue: profileHZValue)
        let textHZValue: String
        if metricHZValue == .bloodPressureHZMetric, let systolicHZValue = measurementHZValue.measurementHSystolic {
            textHZValue = gradeHZValue.map { TierCopyHZ.copyHZ(tierHZValue: $0.gradeHZTier, metricHZValue: .bloodPressureHZMetric) } ?? "需要资料"
        } else if metricHZValue == .oxygenHZMetric {
            textHZValue = measurementHZValue.measurementHOxygen == nil ? "未录入" : "已记录"
        } else {
            textHZValue = gradeHZValue.map { TierCopyHZ.copyHZ(tierHZValue: $0.gradeHZTier, metricHZValue: metricHZValue) } ?? "需要完整资料"
        }
        let positiveHZValue = gradeHZValue?.gradeHZTier.isPositiveHZ ?? false
        return Text(textHZValue)
            .font(.hzCaption2.weight(.semibold))
            .foregroundStyle(positiveHZValue ? HZTheme.accentHZGreen : HZTheme.accentHZOrange)
            .lineLimit(1)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background((positiveHZValue ? HZTheme.accentHZGreen : HZTheme.accentHZOrange).opacity(0.12))
            .clipShape(Capsule())
    }

    private func metricBlockHZ(titleHZValue: String, displayHZValue: String, unitHZValue: String, colorHZValue: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(titleHZValue)
                .font(.hzCaption)
                .foregroundStyle(HZTheme.secondaryHZText)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(displayHZValue)
                    .font(.system(size: 26, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(colorHZValue)
                Text(unitHZValue)
                    .font(.hzCaption2)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func lockedMetricBlockHZ(titleHZValue: String, displayHZValue: String, unitHZValue: String, lockedHZValue: Bool) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 3) {
                Text(titleHZValue)
                    .font(.hzCaption)
                if lockedHZValue {
                    Image(systemName: "lock.fill").font(.system(size: 9))
                }
            }
            .foregroundStyle(HZTheme.secondaryHZText)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(lockedHZValue ? "—" : displayHZValue)
                    .font(.system(size: 26, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(lockedHZValue ? HZTheme.tertiaryHZText : HZTheme.primaryHZText)
                Text(unitHZValue)
                    .font(.hzCaption2)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func metricDisplayValueHZ(metricHZValue: MetricHZ) -> String {
        if metricHZValue == .bloodPressureHZMetric {
            guard let systolicHZValue = measurementHZValue.measurementHSystolic,
                  let diastolicHZValue = measurementHZValue.measurementHDiastolic else { return "——" }
            return "\(Int(systolicHZValue))/\(Int(diastolicHZValue))"
        }
        return HealthMetricsHZEngine.formattedHZ(valueHZValue: HealthMetricsHZEngine.valueHZ(metricHZValue: metricHZValue, measurementHZValue: measurementHZValue), metricHZValue: metricHZValue)
    }
}
