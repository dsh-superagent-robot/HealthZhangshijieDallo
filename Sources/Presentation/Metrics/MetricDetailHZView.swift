// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI
import Charts

extension MetricHZ: Identifiable {
    public var id: String { rawValue }
}

struct MetricDetailHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var paywallHZValue: PaywallHZCoordinator
    @Environment(\.dismiss) private var dismissHZValue

    let metricHZValue: MetricHZ
    var measurementIDHZValue: UUID?

    @State private var isExpandedHZValue = false
    @State private var showProfileEditorHZValue = false

    private var measurementHZValue: MeasurementHZRecord? {
        if let measurementIDHZValue,
           let matchedHZValue = storeHZValue.snapshotHZValue.measurementHZRecords.first(where: { $0.measurementHZID == measurementIDHZValue }) {
            return matchedHZValue
        }
        return storeHZValue.latestMeasurementHZValue
    }

    private var profileHZValue: ProfileHZValue { storeHZValue.profileHZValue }
    private var isPremiumLockedHZValue: Bool { metricHZValue.metricHZIsPremium && !storeHZValue.isPremiumHZValue }
    private var isAvailableHZValue: Bool {
        HealthMetricsHZEngine.metricAvailableHZ(metricHZValue: metricHZValue, profileHZValue: profileHZValue, measurementHZValue: measurementHZValue)
    }

    private var gradeHZValue: GradeHZResult? {
        guard let measurementHZValue else { return nil }
        return GradeHZEngine.gradeHZ(metricHZValue: metricHZValue, measurementHZValue: measurementHZValue, profileHZValue: profileHZValue)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                mainCardHZ
                normCardHZ
                longTextCardHZ
                profileCardHZ
                trendCardHZ
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 30)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle(metricHZValue.displayHZName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    showProfileEditorHZValue = true
                } label: {
                    Image(systemName: "plus.circle")
                        .foregroundStyle(HZTheme.accentHZRed)
                }
                .accessibilityLabel("补充资料")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("关闭") { dismissHZValue() }
                    .foregroundStyle(HZTheme.accentHZRed)
            }
        }
        .sheet(isPresented: $showProfileEditorHZValue) {
            NavigationStack { ProfileEditorHZView() }
        }
        .accessibilityIdentifier("metricDetailScreen")
    }

    private var mainCardHZ: some View {
        ZStack {
            HZCardHZ {
                VStack(alignment: .leading, spacing: 12) {
                    if let measurementHZValue {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(metricHZValue.displayHZName)
                                    .font(.hzTitle2)
                                    .foregroundStyle(HZTheme.primaryHZText)
                                Text(HZFormatHZ.dateTimeHZ(measurementHZValue.measurementHZDate))
                                    .font(.hzFootnote)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                            }
                            Spacer()
                            Image(systemName: metricHZValue.displayHSymbol)
                                .font(.system(size: 24))
                                .foregroundStyle(HZTheme.accentHZRed)
                        }
                        if isAvailableHZValue {
                            HStack(alignment: .firstTextBaseline, spacing: 5) {
                                Text(displayValueHZ)
                                    .font(.system(size: 44, weight: .bold, design: .rounded).monospacedDigit())
                                    .foregroundStyle(HZTheme.primaryHZText)
                                Text(metricHZValue.unitHZName)
                                    .font(.hzSubheadline)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                            }
                            HStack {
                                gradeChipHZ
                                Text(differenceTextHZ)
                                    .font(.hzFootnote)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                            }
                            if let gradeHZValue, let rangeHZValue = gradeHZValue.gradeHZRange {
                                Text("当前档位范围：\(rangeHZValue.gradeHZLower)–\(rangeHZValue.gradeHZUpper) \(metricHZValue.unitHZName)")
                                    .font(.hzCaption)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                            }
                            Text(MetricCopyHZ.whatHZ(metricHZValue: metricHZValue))
                                .font(.hzSubheadline)
                                .foregroundStyle(HZTheme.secondaryHZText)
                                .fixedSize(horizontal: false, vertical: true)
                        } else {
                            Text("资料不足")
                                .font(.hzTitle3)
                                .foregroundStyle(HZTheme.primaryHZText)
                            Text("轻触补全个人资料")
                                .font(.hzSubheadline)
                                .foregroundStyle(HZTheme.secondaryHZText)
                            Button("去补全资料") { showProfileEditorHZValue = true }
                                .buttonStyle(HZCompactButtonStyle())
                        }
                    } else {
                        Text("暂无数据")
                            .font(.hzTitle3)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text("完成一次测量后即可查看这一指标。")
                            .font(.hzSubheadline)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                }
            }
            if isPremiumLockedHZValue {
                HZLockedOverlayHZ(messageHZValue: "高级版解锁指标详情") {
                    paywallHZValue.presentHZ(.heartRateHZPosition)
                }
            }
        }
    }

    private var normCardHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 10) {
                Text("与常模对比")
                    .font(.hzHeadline)
                    .foregroundStyle(HZTheme.primaryHZText)
                GeometryReader { proxyHZValue in
                    let widthHZValue = proxyHZValue.size.width
                    ZStack {
                        Capsule()
                            .fill(HZTheme.ringHZTrack)
                            .frame(width: widthHZValue, height: widthHZValue * 0.5)
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(HZTheme.accentHZOrange)
                                .frame(width: widthHZValue / 3)
                            Rectangle()
                                .fill(HZTheme.accentHZGreen)
                                .frame(width: widthHZValue / 3)
                            Rectangle()
                                .fill(HZTheme.accentHZBlue)
                                .frame(width: widthHZValue / 3)
                        }
                        .frame(width: widthHZValue, height: widthHZValue * 0.5)
                        .clipShape(Capsule())
                        HStack {
                            Text("偏低")
                            Spacer()
                            Text("正常")
                            Spacer()
                            Text("偏高")
                        }
                        .font(.hzCaption2.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                    }
                }
                .frame(height: (UIScreen.main.bounds.width - 68) * 0.5)
                Text(normalRangeTextHZ)
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
    }

    private var longTextCardHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 10) {
                Text("原理说明")
                    .font(.hzHeadline)
                    .foregroundStyle(HZTheme.primaryHZText)
                Text(MetricCopyHZ.explanationHZ(metricHZValue: metricHZValue))
                    .font(.hzSubheadline)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .lineLimit(isExpandedHZValue ? nil : 3)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) { isExpandedHZValue.toggle() }
                } label: {
                    HStack(spacing: 4) {
                        Text(isExpandedHZValue ? "收起说明" : "展开完整说明")
                        Image(systemName: "chevron.down")
                            .rotationEffect(.degrees(isExpandedHZValue ? 180 : 0))
                    }
                    .font(.hzSubheadline.weight(.semibold))
                    .foregroundStyle(HZTheme.accentHZRed)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var profileCardHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 8) {
                Text("档案上下文")
                    .font(.hzHeadline)
                    .foregroundStyle(HZTheme.primaryHZText)
                HStack {
                    profileRowHZ(titleHZValue: "性别", valueHZValue: profileHZValue.profileHZSex.displayHZName)
                    Divider().frame(height: 26)
                    profileRowHZ(titleHZValue: "年龄", valueHZValue: profileHZValue.profileHZAge.map { "\($0) 岁" } ?? "未填写")
                    Divider().frame(height: 26)
                    profileRowHZ(titleHZValue: "身高", valueHZValue: profileHZValue.profileHZHeightCm.map { String(format: "%.0f cm", $0) } ?? "未填写")
                    Divider().frame(height: 26)
                    profileRowHZ(titleHZValue: "体重", valueHZValue: profileHZValue.profileHZWeightKg.map { String(format: "%.0f kg", $0) } ?? "未填写")
                }
                if !profileHZValue.profileHZIsComplete {
                    Button("补全资料以获得准确分档") { showProfileEditorHZValue = true }
                        .font(.hzFootnote.weight(.semibold))
                        .foregroundStyle(HZTheme.accentHZRed)
                }
            }
        }
    }

    private func profileRowHZ(titleHZValue: String, valueHZValue: String) -> some View {
        VStack(spacing: 2) {
            Text(titleHZValue)
                .font(.hzCaption2)
                .foregroundStyle(HZTheme.secondaryHZText)
            Text(valueHZValue)
                .font(.hzCaption.weight(.semibold))
                .foregroundStyle(HZTheme.primaryHZText)
        }
        .frame(maxWidth: .infinity)
    }

    private var trendCardHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 8) {
                Text("最近趋势")
                    .font(.hzHeadline)
                    .foregroundStyle(HZTheme.primaryHZText)
                let pointsHZValue = trendPointsHZ
                if pointsHZValue.isEmpty {
                    Text("暂无数据")
                        .font(.hzCaption)
                        .foregroundStyle(HZTheme.secondaryHZText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 80)
                } else {
                    Chart(Array(pointsHZValue.enumerated()), id: \.offset) { pairHZValue in
                        LineMark(x: .value("序", pairHZValue.offset), y: .value("值", pairHZValue.element))
                            .foregroundStyle(HZTheme.heartHZRed)
                            .interpolationMethod(.catmullRom)
                        PointMark(x: .value("序", pairHZValue.offset), y: .value("值", pairHZValue.element))
                            .foregroundStyle(HZTheme.heartHZRed)
                    }
                    .chartXAxis(.hidden)
                    .chartYAxis(.hidden)
                    .frame(height: 90)
                }
                Text("最近 \(pointsHZValue.count) 次测量")
                    .font(.hzCaption2)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
    }

    private var trendPointsHZ: [Double] {
        storeHZValue.snapshotHZValue.measurementHZActiveRecords.prefix(10).compactMap {
            HealthMetricsHZEngine.valueHZ(metricHZValue: metricHZValue, measurementHZValue: $0)
        }.reversed()
    }

    private var displayValueHZ: String {
        if metricHZValue == .bloodPressureHZMetric {
            guard let systolicHZValue = measurementHZValue?.measurementHSystolic,
                  let diastolicHZValue = measurementHZValue?.measurementHDiastolic else { return "——" }
            return "\(Int(systolicHZValue))/\(Int(diastolicHZValue))"
        }
        return HealthMetricsHZEngine.formattedHZ(valueHZValue: measurementHZValue.flatMap { HealthMetricsHZEngine.valueHZ(metricHZValue: metricHZValue, measurementHZValue: $0) }, metricHZValue: metricHZValue)
    }

    private var gradeChipHZ: some View {
        Text(gradeHZValue.map { TierCopyHZ.copyHZ(tierHZValue: $0.gradeHZTier, metricHZValue: metricHZValue) } ?? "无法分档")
            .font(.hzCaption.weight(.semibold))
            .foregroundStyle((gradeHZValue?.gradeHZTier.isPositiveHZ ?? false) ? HZTheme.accentHZGreen : HZTheme.accentHZOrange)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(((gradeHZValue?.gradeHZTier.isPositiveHZ ?? false) ? HZTheme.accentHZGreen : HZTheme.accentHZOrange).opacity(0.12))
            .clipShape(Capsule())
    }

    private var differenceTextHZ: String {
        guard let gradeHZValue, let rangeHZValue = gradeHZValue.gradeHZRange, let valueHZValue = measurementHZValue.flatMap({ HealthMetricsHZEngine.valueHZ(metricHZValue: metricHZValue, measurementHZValue: $0) }) else {
            return ""
        }
        let centerHZValue = Double(rangeHZValue.gradeHZLower + rangeHZValue.gradeHZUpper) / 2
        let diffHZValue = valueHZValue - centerHZValue
        if abs(diffHZValue) < 0.5 { return "接近该档位中心" }
        return diffHZValue > 0 ? "高于该档位中心 \(String(format: "%.1f", diffHZValue))" : "低于该档位中心 \(String(format: "%.1f", abs(diffHZValue)))"
    }

    private var normalRangeTextHZ: String {
        if metricHZValue == .bloodPressureHZMetric {
            return "正常参考：低于 120/80 mmHg。"
        }
        return "正常参考：\(TierCopyHZ.normalRangeHZ(for: metricHZValue, profileHZValue: profileHZValue))"
    }
}
