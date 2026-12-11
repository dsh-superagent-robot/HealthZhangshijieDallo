// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct TestsHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var paywallHZValue: PaywallHZCoordinator
    let onNavigateHZValue: (HZRoute) -> Void

    @State private var showHealthOverviewHZValue = false

    private var catalogHZValue: TestCatalogHZContent? { ContentHZRepository.testCatalogHZ }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                headerHZ
                groupsSectionHZ
                nutritionCardHZ
                featuredTestsSectionHZ
                yourHealthCardHZ
                articlesSectionHZ
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 26)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showHealthOverviewHZValue) {
            NavigationStack { TestHealthOverviewHZView() }
        }
        .accessibilityIdentifier("testsScreen")
    }

    private var headerHZ: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("测试")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(HZTheme.primaryHZText)
            Text("了解情绪、压力与身体状态，找到适合自己的节奏。")
                .font(.hzFootnote)
                .foregroundStyle(HZTheme.secondaryHZText)
        }
    }

    private var groupsSectionHZ: some View {
        VStack(alignment: .leading, spacing: 12) {
            HZSectionHeaderHZ(titleHZValue: "心理与健康测试", subtitleHZValue: "23 份随包问卷，结果仅作自我了解")
            if let catalogHZValue {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(catalogHZValue.testCatalogHZGroups) { groupHZValue in
                        Button {
                            onNavigateHZValue(.testGroupHZRoute(groupHZValue.testGroupHZID))
                        } label: {
                            groupCardHZ(groupHZValue)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("testGroup_\(groupHZValue.testGroupHZID)")
                    }
                }
            } else {
                HZCardHZ { Text("测试内容加载失败").foregroundStyle(HZTheme.secondaryHZText) }
            }
        }
    }

    private func groupCardHZ(_ groupHZValue: TestGroupHZContent) -> some View {
        let colorHZValue = Color(
            red: groupHZValue.testGroupHZColor.first ?? 0.5,
            green: groupHZValue.testGroupHZColor.dropFirst().first ?? 0.5,
            blue: groupHZValue.testGroupHZColor.dropFirst(2).first ?? 0.5
        )
        return VStack(alignment: .leading, spacing: 9) {
            ZStack {
                Circle().fill(colorHZValue.opacity(0.22)).frame(width: 46, height: 46)
                Image(systemName: groupHZValue.testGroupHZSymbol)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(colorHZValue)
            }
            Text(groupHZValue.testGroupHZTitle)
                .font(.hzHeadline)
                .foregroundStyle(HZTheme.primaryHZText)
            Text("\(groupHZValue.testGroupHZTestIDs.count) 份测试")
                .font(.hzCaption)
                .foregroundStyle(HZTheme.secondaryHZText)
            HStack(spacing: 3) {
                ForEach(0..<min(groupHZValue.testGroupHZTestIDs.count, 4), id: \.self) { _ in
                    Circle().fill(colorHZValue).frame(width: 5, height: 5)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(HZTheme.tertiaryHZText)
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(HZTheme.cardHZBackground)
        .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
    }

    private var featuredTestsSectionHZ: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("重点测试")
                .font(.hzTitle3)
                .foregroundStyle(HZTheme.primaryHZText)
            Button {
                onNavigateHZValue(.heartRiskHZRoute)
            } label: {
                featuredCardHZ(
                    titleHZValue: "心脏风险测试",
                    subtitleHZValue: "11 个步骤，了解你的心血管风险因素",
                    symbolHZValue: "heart.text.square.fill",
                    colorHZValue: HZTheme.heartHZRed,
                    badgeHZValue: "11 步"
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("heartRiskCard")
            Button {
                onNavigateHZValue(.heartHealthHZRoute)
            } label: {
                featuredCardHZ(
                    titleHZValue: "心脏健康测试",
                    subtitleHZValue: "3 次实测 + 运动与恢复，观察心率反应",
                    symbolHZValue: "waveform.path.ecg.rectangle.fill",
                    colorHZValue: HZTheme.accentHZGreen,
                    badgeHZValue: "6 步"
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("heartHealthCard")
        }
    }

    private func featuredCardHZ(titleHZValue: String, subtitleHZValue: String, symbolHZValue: String, colorHZValue: Color, badgeHZValue: String) -> some View {
        HZCardHZ {
            HStack(spacing: 13) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(colorHZValue.opacity(0.15))
                        .frame(width: 52, height: 52)
                    Image(systemName: symbolHZValue)
                        .font(.system(size: 22))
                        .foregroundStyle(colorHZValue)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(titleHZValue)
                        .font(.hzHeadline)
                        .foregroundStyle(HZTheme.primaryHZText)
                    Text(subtitleHZValue)
                        .font(.hzCaption)
                        .foregroundStyle(HZTheme.secondaryHZText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                HZBadgeHZ(textHZValue: badgeHZValue, colorHZValue: colorHZValue)
            }
        }
    }

    private var yourHealthCardHZ: some View {
        Button {
            showHealthOverviewHZValue = true
        } label: {
            HZCardHZ {
                HStack(spacing: 13) {
                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(HZTheme.heartHZRed)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("你的健康")
                            .font(.hzHeadline)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text(storeHZValue.latestMeasurementHZValue.map { "最近测量 \(HZFormatHZ.dateTimeHZ($0.measurementHZDate))" } ?? "还没有测量记录")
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
        .buttonStyle(.plain)
    }

    private var nutritionCardHZ: some View {
        Button {
            onNavigateHZValue(.dietHZRoute)
        } label: {
            HZCardHZ {
                HStack(spacing: 13) {
                    ZStack {
                        Circle().fill(HZTheme.accentHZGreen.opacity(0.2)).frame(width: 48, height: 48)
                        Image(systemName: "carrot.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(HZTheme.accentHZGreen)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("营养")
                            .font(.hzHeadline)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text("选择饮食计划，查看每日餐单与购物清单")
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
        .buttonStyle(.plain)
        .accessibilityIdentifier("nutritionCard")
    }

    private var articlesSectionHZ: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("健康文章")
                .font(.hzTitle3)
                .foregroundStyle(HZTheme.primaryHZText)
            ForEach(ContentHZRepository.articlesHZ) { articleHZValue in
                Button {
                    onNavigateHZValue(.articleHZRoute(articleHZValue.articleHZID))
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [HZTheme.accentHZBlue.opacity(0.55), HZTheme.heartHZRed.opacity(0.55)],
                                        startPoint: .topLeading, endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 84, height: 62)
                            Image(systemName: articleHZValue.articleHZSymbol)
                                .font(.system(size: 24))
                                .foregroundStyle(.white)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(articleHZValue.articleHZTitle)
                                .font(.hzSubheadline.weight(.semibold))
                                .foregroundStyle(HZTheme.primaryHZText)
                                .lineLimit(2)
                            Text("4 页 · 点按左右翻页")
                                .font(.hzCaption2)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(HZTheme.tertiaryHZText)
                    }
                    .padding(12)
                    .background(HZTheme.cardHZBackground)
                    .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("article_\(articleHZValue.articleHZID)")
            }
        }
    }
}

struct TestHealthOverviewHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue
    @State private var selectedMetricHZValue: MetricHZ?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let measurementHZValue = storeHZValue.latestMeasurementHZValue {
                    HZCardHZ {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("最近一次测量")
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.secondaryHZText)
                            HStack(alignment: .firstTextBaseline, spacing: 5) {
                                Text(HealthMetricsHZEngine.formattedHZ(valueHZValue: measurementHZValue.measurementHZPulse, metricHZValue: .pulseHZMetric))
                                    .font(.system(size: 42, weight: .bold, design: .rounded).monospacedDigit())
                                    .foregroundStyle(HZTheme.primaryHZText)
                                Text("bpm")
                                    .font(.hzSubheadline)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                            }
                            Text(HZFormatHZ.dateTimeHZ(measurementHZValue.measurementHZDate))
                                .font(.hzFootnote)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                    }
                }
                ForEach(MetricHZ.detailHZOrder, id: \.self) { metricHZValue in
                    Button {
                        selectedMetricHZValue = metricHZValue
                    } label: {
                        HZCardHZ(paddingHZValue: 14) {
                            HStack {
                                Image(systemName: metricHZValue.displayHSymbol)
                                    .frame(width: 24)
                                    .foregroundStyle(HZTheme.accentHZRed)
                                Text(metricHZValue.displayHZName)
                                    .font(.hzBody)
                                    .foregroundStyle(HZTheme.primaryHZText)
                                Spacer()
                                if let measurementHZValue = storeHZValue.latestMeasurementHZValue {
                                    Text(HealthMetricsHZEngine.formattedHZ(valueHZValue: HealthMetricsHZEngine.valueHZ(metricHZValue: metricHZValue, measurementHZValue: measurementHZValue), metricHZValue: metricHZValue))
                                        .font(.hzBody.weight(.semibold).monospacedDigit())
                                        .foregroundStyle(HZTheme.primaryHZText)
                                    Text(metricHZValue.unitHZName)
                                        .font(.hzCaption2)
                                        .foregroundStyle(HZTheme.secondaryHZText)
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(18)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("你的健康")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("关闭") { dismissHZValue() }
            }
        }
        .sheet(item: $selectedMetricHZValue) { metricHZValue in
            NavigationStack { MetricDetailHZView(metricHZValue: metricHZValue, measurementIDHZValue: nil) }
        }
    }
}

struct TestGroupHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    let groupIDHZValue: String

    private var groupHZValue: TestGroupHZContent? {
        ContentHZRepository.testCatalogHZ?.testCatalogHZGroups.first { $0.testGroupHZID == groupIDHZValue }
    }

    private var testsHZValue: [TestHZContent] {
        guard let groupHZValue, let catalogHZValue = ContentHZRepository.testCatalogHZ else { return [] }
        return groupHZValue.testGroupHZTestIDs.compactMap { idHZValue in
            catalogHZValue.testCatalogHZTests.first { $0.testHZID == idHZValue }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if let groupHZValue {
                    HStack(spacing: 12) {
                        Image(systemName: groupHZValue.testGroupHZSymbol)
                            .font(.system(size: 26))
                            .foregroundStyle(groupColorHZ)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(groupHZValue.testGroupHZTitle)
                                .font(.hzTitle2)
                                .foregroundStyle(HZTheme.primaryHZText)
                            Text("\(testsHZValue.count) 份测试，点击查看介绍")
                                .font(.hzFootnote)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                        Spacer()
                    }
                    .padding(.bottom, 4)
                }
                ForEach(testsHZValue) { testHZValue in
                    NavigationLink(value: HZRoute.testDetailHZRoute(testHZValue.testHZID)) {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(groupColorHZ.opacity(0.16))
                                    .frame(width: 46, height: 46)
                                Image(systemName: testHZValue.testHZIcon)
                                    .font(.system(size: 20))
                                    .foregroundStyle(groupColorHZ)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(testHZValue.testHZTitle)
                                    .font(.hzHeadline)
                                    .foregroundStyle(HZTheme.primaryHZText)
                                Text("\(testHZValue.testHZQuestions.count) 题 · 约 \(max(2, testHZValue.testHZQuestions.count / 4)) 分钟")
                                    .font(.hzCaption)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(HZTheme.tertiaryHZText)
                        }
                        .padding(14)
                        .background(HZTheme.cardHZBackground)
                        .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("testRow_\(testHZValue.testHZID)")
                }
            }
            .padding(18)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle(groupHZValue?.testGroupHZTitle ?? "测试")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var groupColorHZ: Color {
        let componentsHZValue = groupHZValue?.testGroupHZColor ?? [0.5, 0.5, 0.5]
        return Color(
            red: componentsHZValue.first ?? 0.5,
            green: componentsHZValue.dropFirst().first ?? 0.5,
            blue: componentsHZValue.dropFirst(2).first ?? 0.5
        )
    }
}
