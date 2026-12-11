// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

enum TestScoringHZ {
    static func scoreHZ(testHZValue: TestHZContent, answersHZValue: [Int]) -> (scoreHZValue: Int, resultHZValue: TestResultSectionHZContent?, belowRangeHZValue: Bool) {
        guard !answersHZValue.isEmpty else { return (0, testHZValue.testHZResults.first, false) }
        let rawScoreHZValue: Int
        if testHZValue.testHZCalculation == "mode" {
            var frequencyHZValue: [Int: Int] = [:]
            for answerHZValue in answersHZValue {
                frequencyHZValue[answerHZValue, default: 0] += 1
            }
            let modeHZValue = frequencyHZValue.max { lhsHZValue, rhsHZValue in
                if lhsHZValue.value == rhsHZValue.value { return lhsHZValue.key < rhsHZValue.key }
                return lhsHZValue.value < rhsHZValue.value
            }?.key ?? 0
            let maxScoreHZValue = max(testHZValue.testHZScale.max() ?? 1, 1)
            let maxEndHZValue = testHZValue.testHZResults.last?.testResultHZEnd ?? maxScoreHZValue
            rawScoreHZValue = Int((Double(modeHZValue) / Double(maxScoreHZValue) * Double(maxEndHZValue)).rounded())
        } else {
            rawScoreHZValue = answersHZValue.reduce(0, +)
        }
        let firstStartHZValue = testHZValue.testHZResults.first?.testResultHZStart ?? 0
        let belowRangeHZValue = rawScoreHZValue < firstStartHZValue
        let resultHZValue = testHZValue.testHZResults.first { rawScoreHZValue <= $0.testResultHZEnd }
            ?? testHZValue.testHZResults.last
        return (rawScoreHZValue, resultHZValue, belowRangeHZValue)
    }
}

struct TestDisclaimerHZView: View {
    @Environment(\.dismiss) private var dismissHZValue
    let onAcceptHZValue: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "heart.fill")
                .font(.system(size: 46))
                .foregroundStyle(HZTheme.heartHZRed)
            Text("测试免责声明")
                .font(.hzTitle2)
                .foregroundStyle(HZTheme.primaryHZText)
            Text("本测试的结果不能被视为医疗诊断或建议。如果你担心自己的心脏，或正在经历持续、急性的症状，请咨询医生。")
                .font(.hzBody)
                .foregroundStyle(HZTheme.secondaryHZText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Text("测试不能替代专业医疗建议、诊断或治疗。更多信息请参阅服务条款第十二节。")
                .font(.hzFootnote)
                .foregroundStyle(HZTheme.tertiaryHZText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Button("我已知晓") {
                onAcceptHZValue()
                dismissHZValue()
            }
            .buttonStyle(HZPrimaryButtonStyle())
            .padding(.horizontal, 28)
            Button("关闭") { dismissHZValue() }
                .font(.hzSubheadline)
                .foregroundStyle(HZTheme.secondaryHZText)
            Spacer()
        }
        .presentationDetents([.large])
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .accessibilityIdentifier("testDisclaimerScreen")
    }
}

struct TestDetailHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var paywallHZValue: PaywallHZCoordinator

    let testIDHZValue: Int
    @State private var showRunHZValue = false
    @State private var showDisclaimerHZValue = false

    private var testHZValue: TestHZContent? {
        ContentHZRepository.testCatalogHZ?.testCatalogHZTests.first { $0.testHZID == testIDHZValue }
    }

    private var groupHZValue: TestGroupHZContent? {
        ContentHZRepository.testCatalogHZ?.testCatalogHZGroups.first { $0.testGroupHZID == testHZValue?.testHZGroup }
    }

    private var historyHZValue: [AssessmentResultHZRecord] {
        storeHZValue.snapshotHZValue.assessmentResultHZRecords
            .filter { $0.assessmentHZKind == .questionnaireHZKind && $0.assessmentHZReferenceID == testIDHZValue }
            .sorted { $0.assessmentHZDate > $1.assessmentHZDate }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let testHZValue {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle().fill(groupColorHZ.opacity(0.18)).frame(width: 64, height: 64)
                            Image(systemName: testHZValue.testHZIcon)
                                .font(.system(size: 27))
                                .foregroundStyle(groupColorHZ)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(testHZValue.testHZTitle)
                                .font(.hzTitle)
                                .foregroundStyle(HZTheme.primaryHZText)
                            Text("\(testHZValue.testHZQuestions.count) 题 · 约 \(max(2, testHZValue.testHZQuestions.count / 4)) 分钟")
                                .font(.hzFootnote)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                    }
                    .padding(.top, 8)
                    Text(testHZValue.testHZSummary)
                        .font(.hzBody)
                        .foregroundStyle(HZTheme.primaryHZText)
                        .fixedSize(horizontal: false, vertical: true)
                    if !testHZValue.testHZWarnings.isEmpty {
                        Text(testHZValue.testHZWarnings)
                            .font(.hzFootnote)
                            .foregroundStyle(HZTheme.secondaryHZText)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(HZTheme.placeholderHZSurface.opacity(0.65))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    HZCardHZ {
                        VStack(alignment: .leading, spacing: 6) {
                            Label("答题说明", systemImage: "checklist")
                                .font(.hzHeadline)
                                .foregroundStyle(HZTheme.primaryHZText)
                            Text("请根据最近两周的真实感受作答。每题只有一个选项，提交后即可查看结果。")
                                .font(.hzSubheadline)
                                .foregroundStyle(HZTheme.secondaryHZText)
                            Text("本测试不构成医学诊断，如持续感到困扰请咨询专业人士。")
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.tertiaryHZText)
                        }
                    }
                    Button {
                        startHZ()
                    } label: {
                        Text("开始测试")
                    }
                    .buttonStyle(HZPrimaryButtonStyle())
                    .accessibilityIdentifier("startTestButton")
                    if !historyHZValue.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("历史结果")
                                .font(.hzTitle3)
                                .foregroundStyle(HZTheme.primaryHZText)
                            ForEach(historyHZValue.prefix(5)) { resultHZValue in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(resultHZValue.assessmentHZLevelTitle)
                                            .font(.hzSubheadline.weight(.semibold))
                                            .foregroundStyle(HZTheme.primaryHZText)
                                        Text(HZFormatHZ.dateTimeHZ(resultHZValue.assessmentHZDate))
                                            .font(.hzCaption)
                                            .foregroundStyle(HZTheme.secondaryHZText)
                                    }
                                    Spacer()
                                    Text("\(resultHZValue.assessmentHZScore) 分")
                                        .font(.hzSubheadline.weight(.semibold))
                                        .foregroundStyle(HZTheme.accentHZRed)
                                }
                                .padding(12)
                                .background(HZTheme.cardHZBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                        }
                    }
                } else {
                    Text("测试内容加载失败")
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
            }
            .padding(18)
            .padding(.bottom, 24)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle(testHZValue?.testHZTitle ?? "测试")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showRunHZValue) {
            TestRunHZView(testHZValue: testHZValue)
        }
        .sheet(isPresented: $showDisclaimerHZValue) {
            TestDisclaimerHZView {
                var settingsHZValue = storeHZValue.snapshotHZValue.settingsHZValue
                settingsHZValue.settingsHZDisclaimerAccepted = true
                Task { await storeHZValue.applyQuietlyHZ(.updateSettingsHZState(settingsHZValue)) }
                showRunHZValue = true
            }
        }
    }

    private var groupColorHZ: Color {
        let componentsHZValue = groupHZValue?.testGroupHZColor ?? [0.5, 0.5, 0.5]
        return Color(
            red: componentsHZValue.first ?? 0.5,
            green: componentsHZValue.dropFirst().first ?? 0.5,
            blue: componentsHZValue.dropFirst(2).first ?? 0.5
        )
    }

    private func startHZ() {
        if storeHZValue.snapshotHZValue.settingsHZValue.settingsHZDisclaimerAccepted {
            showRunHZValue = true
        } else {
            showDisclaimerHZValue = true
        }
    }
}

struct TestRunHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue
    let testHZValue: TestHZContent?

    @State private var answersHZValue: [Int?]
    @State private var currentIndexHZValue = 0
    @State private var submittedResultHZValue: TestResultSummaryHZ?
    @State private var isSavingHZValue = false
    @State private var errorHZValue: String?

    init(testHZValue: TestHZContent?) {
        self.testHZValue = testHZValue
        _answersHZValue = State(initialValue: Array(repeating: nil, count: testHZValue?.testHZQuestions.count ?? 0))
    }

    var body: some View {
        Group {
            if let submittedResultHZValue {
                testResultViewHZ(submittedResultHZValue)
            } else if let testHZValue, currentIndexHZValue < testHZValue.testHZQuestions.count {
                questionViewHZ(testHZValue)
            } else {
                Text("测试内容加载失败")
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle(submittedResultHZValue == nil ? (testHZValue?.testHZTitle ?? "测试") : "测试结果")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("关闭") { dismissHZValue() }
            }
        }
        .alert("保存失败", isPresented: Binding(
            get: { errorHZValue != nil },
            set: { if !$0 { errorHZValue = nil } }
        )) {
            Button("好", role: .cancel) { errorHZValue = nil }
        } message: {
            Text(errorHZValue ?? "")
        }
        .accessibilityIdentifier("testRunScreen")
    }

    private func questionViewHZ(_ testHZValue: TestHZContent) -> some View {
        let questionHZValue = testHZValue.testHZQuestions[currentIndexHZValue]
        let progressHZValue = Double(currentIndexHZValue + 1) / Double(testHZValue.testHZQuestions.count)
        return VStack(spacing: 0) {
            VStack(spacing: 8) {
                HStack {
                    Text("第 \(currentIndexHZValue + 1) / \(testHZValue.testHZQuestions.count) 题")
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.secondaryHZText)
                    Spacer()
                    Text("\(Int(progressHZValue * 100))%")
                        .font(.hzCaption.weight(.semibold))
                        .foregroundStyle(HZTheme.accentHZRed)
                }
                ProgressView(value: progressHZValue)
                    .tint(HZTheme.accentHZRed)
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(questionHZValue.testQuestionHZText)
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundStyle(HZTheme.primaryHZText)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 18)
                    VStack(spacing: 10) {
                        ForEach(Array(questionHZValue.testQuestionHZAnswers.enumerated()), id: \.offset) { pairHZValue in
                            Button {
                                answersHZValue[currentIndexHZValue] = pairHZValue.element.testAnswerHZScore
                            } label: {
                                HStack {
                                    Text(pairHZValue.element.testAnswerHZText)
                                        .font(.hzBody)
                                        .foregroundStyle(HZTheme.primaryHZText)
                                    Spacer()
                                    Image(systemName: answersHZValue[currentIndexHZValue] == pairHZValue.element.testAnswerHZScore ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 20))
                                        .foregroundStyle(answersHZValue[currentIndexHZValue] == pairHZValue.element.testAnswerHZScore ? HZTheme.accentHZRed : HZTheme.secondaryHZSurface)
                                }
                                .padding(15)
                                .background(HZTheme.cardHZBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                                        .stroke(answersHZValue[currentIndexHZValue] == pairHZValue.element.testAnswerHZScore ? HZTheme.accentHZRed : Color.clear, lineWidth: 1.2)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            HStack(spacing: 10) {
                if currentIndexHZValue > 0 {
                    Button("上一题") {
                        withAnimation(.easeInOut(duration: 0.2)) { currentIndexHZValue -= 1 }
                    }
                    .buttonStyle(HZSecondaryButtonStyle())
                }
                Button(currentIndexHZValue == testHZValue.testHZQuestions.count - 1 ? "提交" : "下一题") {
                    advanceHZ(testHZValue)
                }
                .buttonStyle(HZPrimaryButtonStyle(enabledHZValue: answersHZValue[currentIndexHZValue] != nil))
                .disabled(answersHZValue[currentIndexHZValue] == nil || isSavingHZValue)
                .overlay {
                    if isSavingHZValue { ProgressView().tint(.white) }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 12)
            .background(HZTheme.pageHZBackground.opacity(0.98).ignoresSafeArea(edges: .bottom))
        }
    }

    private func advanceHZ(_ testHZValue: TestHZContent) {
        guard answersHZValue[currentIndexHZValue] != nil else { return }
        if currentIndexHZValue < testHZValue.testHZQuestions.count - 1 {
            withAnimation(.easeInOut(duration: 0.2)) { currentIndexHZValue += 1 }
        } else {
            submitHZ(testHZValue)
        }
    }

    private func submitHZ(_ testHZValue: TestHZContent) {
        guard !isSavingHZValue else { return }
        let answersHZ = answersHZValue.compactMap { $0 }
        let scoredHZValue = TestScoringHZ.scoreHZ(testHZValue: testHZValue, answersHZValue: answersHZ)
        guard let resultHZValue = scoredHZValue.resultHZValue else {
            errorHZValue = "结果区间缺失"
            return
        }
        isSavingHZValue = true
        let recordHZValue = AssessmentResultHZRecord(
            assessmentHZID: UUID(),
            assessmentHZKind: .questionnaireHZKind,
            assessmentHZReferenceID: testHZValue.testHZID,
            assessmentHZTitle: testHZValue.testHZTitle,
            assessmentHZDate: Date(),
            assessmentHZScore: scoredHZValue.scoreHZValue,
            assessmentHZSecondaryScore: 0,
            assessmentHZLevelTitle: resultHZValue.testResultHZTitle,
            assessmentHZLevelDetail: resultHZValue.testResultHZDescription + (scoredHZValue.belowRangeHZValue ? "\n结果低于该测试的常见区间，请核对作答。" : ""),
            assessmentHZProgressVisible: testHZValue.testHZResultProgressVisible
        )
        Task {
            defer { isSavingHZValue = false }
            do {
                _ = try await storeHZValue.applyHZ(.saveAssessmentHZRecord(recordHZValue))
                submittedResultHZValue = TestResultSummaryHZ(
                    titleHZValue: testHZValue.testHZTitle,
                    levelHZValue: resultHZValue.testResultHZTitle,
                    detailHZValue: resultHZValue.testResultHZDescription + (scoredHZValue.belowRangeHZValue ? "\n结果低于该测试的常见区间，请核对作答。" : ""),
                    scoreHZValue: scoredHZValue.scoreHZValue,
                    maximumHZValue: max(resultHZValue.testResultHZEnd, 1),
                    showsProgressHZValue: testHZValue.testHZResultProgressVisible
                )
            } catch {
                errorHZValue = error.localizedDescription
            }
        }
    }

    private func testResultViewHZ(_ resultHZValue: TestResultSummaryHZ) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                ZStack {
                    Circle().fill(HZTheme.heartHZRed.opacity(0.12)).frame(width: 120, height: 120)
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 54))
                        .foregroundStyle(HZTheme.heartHZRed)
                }
                Text(resultHZValue.levelHZValue)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(HZTheme.primaryHZText)
                Text(resultHZValue.titleHZValue)
                    .font(.hzSubheadline)
                    .foregroundStyle(HZTheme.secondaryHZText)
                Text(resultHZValue.detailHZValue)
                    .font(.hzBody)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                if resultHZValue.showsProgressHZValue {
                    VStack(spacing: 5) {
                        ProgressView(value: min(Double(resultHZValue.scoreHZValue) / Double(resultHZValue.maximumHZValue), 1))
                            .tint(HZTheme.heartHZRed)
                        HStack {
                            Text("得分 \(resultHZValue.scoreHZValue)")
                            Spacer()
                            Text("区间上界 \(resultHZValue.maximumHZValue)")
                        }
                        .font(.hzCaption)
                        .foregroundStyle(HZTheme.secondaryHZText)
                    }
                }
                Text("本测试结果不能替代专业医疗建议、诊断或治疗。如持续感到困扰，请咨询专业人士。")
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.tertiaryHZText)
                    .multilineTextAlignment(.center)
                    .padding(12)
                    .background(HZTheme.placeholderHZSurface.opacity(0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                Button("完成") { dismissHZValue() }
                    .buttonStyle(HZPrimaryButtonStyle())
            }
            .padding(24)
        }
    }
}

struct TestResultSummaryHZ {
    let titleHZValue: String
    let levelHZValue: String
    let detailHZValue: String
    let scoreHZValue: Int
    let maximumHZValue: Int
    let showsProgressHZValue: Bool
}
