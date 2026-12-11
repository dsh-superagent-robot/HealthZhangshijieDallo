// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI
import Charts

struct ResultDetailHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var paywallHZValue: PaywallHZCoordinator

    let measurementHZValue: MeasurementHZRecord
    let onContinueHZValue: () -> Void
    let onMetricHZValue: (MetricHZ) -> Void

    @State private var expandedMetricHZValue: MetricHZ?
    @State private var showProfileEditorHZValue = false

    private var profileHZValue: ProfileHZValue { storeHZValue.profileHZValue }
    private var isPremiumHZValue: Bool { storeHZValue.isPremiumHZValue }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(spacing: 16) {
                    chartSectionHZ
                    singleMetricSectionHZ(metricsHZValue: [.pulseHZMetric, .hrvHZMetric, .sdnnHZMetric, .rmssdHZMetric])
                    singleMetricSectionHZ(metricsHZValue: [.covHZMetric, .pnn50HZMetric, .stressHZMetric, .energyHZMetric])
                    detailedSectionHZ
                }
                .padding(.horizontal, 18)
                .padding(.top, 6)
                .padding(.bottom, 110)
            }
            Button("继续") { onContinueHZValue() }
                .buttonStyle(HZPrimaryButtonStyle())
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 8)
                .background(HZTheme.pageHZBackground.opacity(0.98).ignoresSafeArea(edges: .bottom))
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .accessibilityIdentifier("resultDetailScreen")
        .sheet(isPresented: $showProfileEditorHZValue) {
            NavigationStack { ProfileEditorHZView() }
        }
    }

    private var chartSectionHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 10) {
                Text("本次心率与变异性")
                    .font(.hzHeadline)
                    .foregroundStyle(HZTheme.primaryHZText)
                Chart {
                    BarMark(
                        x: .value("指标", "心率"),
                        y: .value("值", measurementHZValue.measurementHZPulse)
                    )
                    .foregroundStyle(HZTheme.heartHZRed)
                    BarMark(
                        x: .value("指标", "HRV"),
                        y: .value("值", measurementHZValue.measurementHZHRV)
                    )
                    .foregroundStyle(HZTheme.accentHZGreen)
                    BarMark(
                        x: .value("指标", "SDNN"),
                        y: .value("值", measurementHZValue.measurementHSDNN)
                    )
                    .foregroundStyle(HZTheme.accentHZBlue)
                    BarMark(
                        x: .value("指标", "RMSSD"),
                        y: .value("值", measurementHZValue.measurementHRMSSD)
                    )
                    .foregroundStyle(HZTheme.accentHZOrange)
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { valueHZValue in
                        AxisGridLine().foregroundStyle(HZTheme.secondaryHZSurface)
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
                Text("心率单位为 bpm，HRV/SDNN/RMSSD 单位为 ms。")
                    .font(.hzCaption2)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
    }

    private func singleMetricSectionHZ(metricsHZValue: [MetricHZ]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(metricsHZValue, id: \.self) { metricHZValue in
                    singleMetricCardHZ(metricHZValue)
                }
            }
        }
    }

    private func singleMetricCardHZ(_ metricHZValue: MetricHZ) -> some View {
        let availableHZValue = HealthMetricsHZEngine.metricAvailableHZ(metricHZValue: metricHZValue, profileHZValue: profileHZValue, measurementHZValue: measurementHZValue)
        let premiumLockedHZValue = metricHZValue.metricHZIsPremium && !isPremiumHZValue
        return Button {
            if premiumLockedHZValue {
                paywallHZValue.presentHZ(.heartRateHZPosition)
            } else if availableHZValue {
                onMetricHZValue(metricHZValue)
            }
        } label: {
            HZCardHZ(paddingHZValue: 14) {
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Text(metricHZValue.displayHZName)
                            .font(.hzCaption.weight(.semibold))
                            .foregroundStyle(HZTheme.secondaryHZText)
                        Spacer()
                        if premiumLockedHZValue {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 11))
                                .foregroundStyle(HZTheme.accentHZOrange)
                        }
                    }
                    if premiumLockedHZValue {
                        Text("高级版")
                            .font(.hzSubheadline.weight(.semibold))
                            .foregroundStyle(HZTheme.tertiaryHZText)
                    } else if availableHZValue {
                        HStack(alignment: .firstTextBaseline, spacing: 3) {
                            Text(HealthMetricsHZEngine.formattedHZ(valueHZValue: HealthMetricsHZEngine.valueHZ(metricHZValue: metricHZValue, measurementHZValue: measurementHZValue), metricHZValue: metricHZValue))
                                .font(.system(size: 24, weight: .bold, design: .rounded).monospacedDigit())
                                .foregroundStyle(HZTheme.primaryHZText)
                            Text(metricHZValue.unitHZName)
                                .font(.hzCaption2)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                    } else {
                        Text("数据不足")
                            .font(.hzSubheadline)
                            .foregroundStyle(HZTheme.tertiaryHZText)
                    }
                    if availableHZValue, !premiumLockedHZValue, metricHZValue != .pulseHZMetric {
                        Text(TierCopyHZ.normalRangeHZ(for: metricHZValue, profileHZValue: profileHZValue))
                            .font(.hzCaption2)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var detailedSectionHZ: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("详细信息")
                .font(.hzTitle3)
                .foregroundStyle(HZTheme.primaryHZText)
                .padding(.top, 4)
            ForEach([MetricHZ.respiratoryHZMetric, .systemHZMetric, .heartScoreHZMetric, .bloodPressureHZMetric, .oxygenHZMetric], id: \.self) { metricHZValue in
                detailedCardHZ(metricHZValue)
            }
            if !profileHZValue.profileHZIsComplete {
                HZCardHZ {
                    HStack(spacing: 12) {
                        Image(systemName: "person.crop.circle.badge.exclamationmark")
                            .font(.system(size: 22))
                            .foregroundStyle(HZTheme.accentHZOrange)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("更多数据")
                                .font(.hzHeadline)
                                .foregroundStyle(HZTheme.primaryHZText)
                            Text("补全个人资料后可获得能量、心脏评分等个性化解读。")
                                .font(.hzFootnote)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                        Spacer()
                        Button("去补全") { showProfileEditorHZValue = true }
                            .buttonStyle(HZCompactButtonStyle())
                    }
                }
            }
        }
    }

    private func detailedCardHZ(_ metricHZValue: MetricHZ) -> some View {
        let availableHZValue = HealthMetricsHZEngine.metricAvailableHZ(metricHZValue: metricHZValue, profileHZValue: profileHZValue, measurementHZValue: measurementHZValue)
        let premiumLockedHZValue = metricHZValue.metricHZIsPremium && !isPremiumHZValue
        let gradeHZValue = GradeHZEngine.gradeHZ(metricHZValue: metricHZValue, measurementHZValue: measurementHZValue, profileHZValue: profileHZValue)
        return ZStack {
            HZCardHZ {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label(metricHZValue.displayHZName, systemImage: metricHZValue.displayHSymbol)
                            .font(.hzHeadline)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Spacer()
                        if premiumLockedHZValue {
                            HZBadgeHZ(textHZValue: "高级版", colorHZValue: HZTheme.accentHZOrange)
                        } else if availableHZValue {
                            Text(gradeHZValue.map { TierCopyHZ.copyHZ(tierHZValue: $0.gradeHZTier, metricHZValue: metricHZValue) } ?? "无法分档")
                                .font(.hzCaption2.weight(.semibold))
                                .foregroundStyle((gradeHZValue?.gradeHZTier.isPositiveHZ ?? false) ? HZTheme.accentHZGreen : HZTheme.accentHZOrange)
                        }
                    }
                    if !availableHZValue {
                        HStack(spacing: 8) {
                            Image(systemName: "questionmark.circle")
                            Text(metricHZValue == .bloodPressureHZMetric || metricHZValue == .oxygenHZMetric ? "轻触补录数据" : "资料不足")
                            Spacer()
                        }
                        .font(.hzSubheadline)
                        .foregroundStyle(HZTheme.secondaryHZText)
                    } else if metricHZValue == .bloodPressureHZMetric {
                        if let systolicHZValue = measurementHZValue.measurementHSystolic, let diastolicHZValue = measurementHZValue.measurementHDiastolic {
                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                Text("\(Int(systolicHZValue))/\(Int(diastolicHZValue))")
                                    .font(.system(size: 30, weight: .bold, design: .rounded).monospacedDigit())
                                    .foregroundStyle(HZTheme.primaryHZText)
                                Text("mmHg")
                                    .font(.hzFootnote)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                            }
                        }
                    } else if metricHZValue == .oxygenHZMetric {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(HealthMetricsHZEngine.formattedHZ(valueHZValue: measurementHZValue.measurementHOxygen, metricHZValue: metricHZValue))
                                .font(.system(size: 30, weight: .bold, design: .rounded).monospacedDigit())
                                .foregroundStyle(HZTheme.primaryHZText)
                            Text("%")
                                .font(.hzFootnote)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                    } else {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(HealthMetricsHZEngine.formattedHZ(valueHZValue: HealthMetricsHZEngine.valueHZ(metricHZValue: metricHZValue, measurementHZValue: measurementHZValue), metricHZValue: metricHZValue))
                                .font(.system(size: 30, weight: .bold, design: .rounded).monospacedDigit())
                                .foregroundStyle(HZTheme.primaryHZText)
                            Text(metricHZValue.unitHZName)
                                .font(.hzFootnote)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                        if metricHZValue == .systemHZMetric {
                            GeometryReader { proxyHZValue in
                                HStack(spacing: 1) {
                                    Rectangle().fill(HZTheme.heartHZRed).frame(width: proxyHZValue.size.width * measurementHZValue.measurementHLF / 100)
                                    Rectangle().fill(HZTheme.accentHZBlue).frame(width: proxyHZValue.size.width * measurementHZValue.measurementHHF / 100)
                                    Rectangle().fill(HZTheme.accentHZGreen).frame(width: proxyHZValue.size.width * measurementHZValue.measurementHVLF / 100)
                                }
                            }
                            .frame(height: 10)
                            .clipShape(Capsule())
                        }
                    }
                    Divider()
                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            expandedMetricHZValue = expandedMetricHZValue == metricHZValue ? nil : metricHZValue
                        }
                    } label: {
                        HStack {
                            Text(expandedMetricHZValue == metricHZValue ? "收起说明" : "了解原理说明")
                                .font(.hzSubheadline.weight(.semibold))
                                .foregroundStyle(HZTheme.accentHZRed)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(HZTheme.accentHZRed)
                                .rotationEffect(.degrees(expandedMetricHZValue == metricHZValue ? 180 : 0))
                        }
                    }
                    .buttonStyle(.plain)
                    if expandedMetricHZValue == metricHZValue {
                        Text(MetricCopyHZ.explanationHZ(metricHZValue: metricHZValue))
                            .font(.hzFootnote)
                            .foregroundStyle(HZTheme.secondaryHZText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            if premiumLockedHZValue {
                HZLockedOverlayHZ {
                    paywallHZValue.presentHZ(.heartRateHZPosition)
                }
            }
        }
    }
}

enum MetricCopyHZ {
    static func explanationHZ(metricHZValue: MetricHZ) -> String {
        switch metricHZValue {
        case .pulseHZMetric, .hrvHZMetric:
            "脉迹的心率与 HRV 测量基于接触式光电容积脉搏波（PPG）：指尖接触手机摄像头，检测动脉血容量搏动引起的光吸收变化。"
        case .sdnnHZMetric:
            "SDNN 是所有 RR 间期（相邻心跳之间的距离）的标准差，通过接触式 PPG 计算得到。它反映整体心率变异性。"
        case .rmssdHZMetric:
            "RMSSD 是相邻正常心跳间期差值的均方根，由 HRV 推导而来，是评估自主神经系统活动的常用指标。"
        case .covHZMetric:
            "CoV（变异系数）是正常心跳间期差值的标准差与均值之比，由 HRV 推导得到。"
        case .pnn50HZMetric:
            "PNN50 表示相邻 RR 间期相差超过 50 毫秒的百分比，由 HRV 推导得到。"
        case .lfHZMetric, .hfHZMetric, .vlfHZMetric, .systemHZMetric:
            "频谱分析通过非参数方法计算 NN 间期波动的功率，量化心率的频率成分，并展示与特定调节活动相关的不同频率成分比例。"
        case .stressHZMetric:
            "压力等级基于 Baevsky 应激指数计算。应激指数反映紧张状态下心律与心跳间隔的变化。"
        case .stressIndexHZMetric:
            "应激指数是 Baevsky 提出的自主神经调节指标，对身心压力较为敏感。"
        case .energyHZMetric:
            "能量等级综合基础代谢率、身体活动水平、年龄、性别、体重与睡眠质量等因素计算。"
        case .heartScoreHZMetric:
            "心脏评分综合心率以及 RMSSD、SDNN 等 HRV 指标相对正常值的偏离程度计算。"
        case .respiratoryHZMetric:
            "脉迹通过训练好的神经网络从 PPG 信号中估计呼吸率。呼吸模式会反映在 PPG 信号的特定变化中。"
        case .bloodPressureHZMetric:
            "血压衡量心脏把血液泵向全身时对血管壁的压力。收缩压是心脏搏动时的压力，舒张压是心脏放松时的压力。"
        case .oxygenHZMetric:
            "血氧饱和度表示血液中携带氧气的血红蛋白比例。正常水平通常为 95% 或更高。"
        }
    }

    static func whatHZ(metricHZValue: MetricHZ) -> String {
        switch metricHZValue {
        case .pulseHZMetric:
            "心率是每分钟心跳的次数，是最基础的心血管指标之一。"
        case .hrvHZMetric:
            "心率变异性反映相邻心跳间隔的变化程度，通常越高表示自主神经调节越灵活。"
        case .sdnnHZMetric:
            "SDNN（正常到正常间期标准差）衡量连续心跳之间的变异性，受交感与副交感神经活动影响。"
        case .rmssdHZMetric:
            "RMSSD 是相邻正常心跳间期差值的均方根，被广泛视为评估自主神经系统活动最有效、最准确的指标之一。"
        case .covHZMetric:
            "变异系数把心率变异性标准化为相对值，便于在不同心率水平下比较。"
        case .pnn50HZMetric:
            "PNN50 衡量心跳间隔的短时变化比例，数值越高通常代表迷走神经活动越活跃。"
        case .stressHZMetric:
            "压力是身体对生理或情绪压力的反应。脉迹基于应激指数估计压力水平，并做平滑与归一化处理。"
        case .energyHZMetric:
            "能量反映你当前可用于日常活动的身心资源，睡眠模式在其中起关键作用。"
        case .heartScoreHZMetric:
            "心脏评分是一个综合指标，基于心率与 HRV 类指标相对正常值的偏离。"
        case .respiratoryHZMetric:
            "呼吸率是每分钟呼吸次数，脉迹使用与心率测量相同的 PPG 技术估计。"
        case .bloodPressureHZMetric:
            "血压是血液对血管壁施加的压力，通常以收缩压/舒张压表示。"
        case .oxygenHZMetric:
            "血氧饱和度是血液中氧气含量的估计值，常用脉搏血氧法测量。"
        case .lfHZMetric, .hfHZMetric, .vlfHZMetric, .systemHZMetric:
            "系统互动展示身体各系统如何相互影响心脏活动，包括高频、低频与极低频三个频段。"
        case .stressIndexHZMetric:
            "应激指数越高，通常代表身体承受的压力越大。"
        }
    }
}
