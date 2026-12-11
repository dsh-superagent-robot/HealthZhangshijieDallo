// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct HeartRiskHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue

    @State private var stepIndexHZValue = 0
    @State private var selectedOptionsHZValue: [Set<Int>]
    @State private var resultHZValue: HeartRiskResultHZ?
    @State private var isSavingHZValue = false
    @State private var errorHZValue: String?

    private var riskHZValue: RiskTestHZContent? { ContentHZRepository.testCatalogHZ?.testCatalogHZRisk }
    private var stepsHZValue: [RiskStepHZContent] { riskHZValue?.riskTestHZSteps ?? [] }

    init() {
        let countHZValue = ContentHZRepository.testCatalogHZ?.testCatalogHZRisk.riskTestHZSteps.count ?? 11
        _selectedOptionsHZValue = State(initialValue: Array(repeating: [], count: countHZValue))
    }

    var body: some View {
        Group {
            if let resultHZValue {
                resultViewHZ(resultHZValue)
            } else if let riskHZValue, stepIndexHZValue < stepsHZValue.count {
                stepViewHZ(riskHZValue: riskHZValue)
            } else {
                Text("测试内容加载失败")
            }
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle(resultHZValue == nil ? "心脏风险测试" : "风险结果")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(resultHZValue != nil)
        .toolbar {
            if resultHZValue != nil {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismissHZValue() }
                }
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
        .accessibilityIdentifier("heartRiskScreen")
    }

    private func stepViewHZ(riskHZValue: RiskTestHZContent) -> some View {
        let stepHZValue = stepsHZValue[stepIndexHZValue]
        let progressHZValue = Double(stepIndexHZValue + 1) / Double(max(stepsHZValue.count, 1))
        return VStack(spacing: 0) {
            VStack(spacing: 8) {
                HStack {
                    Text("第 \(stepIndexHZValue + 1) / \(stepsHZValue.count) 步")
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.secondaryHZText)
                    Spacer()
                    if stepHZValue.riskStepHZAction.lowercased() == "profile" {
                        HZBadgeHZ(textHZValue: "档案", colorHZValue: HZTheme.accentHZBlue)
                    }
                }
                ProgressView(value: progressHZValue)
                    .tint(HZTheme.heartHZRed)
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(stepHZValue.riskStepHZTitle)
                        .font(.system(size: 25, weight: .bold, design: .rounded))
                        .foregroundStyle(HZTheme.primaryHZText)
                    if stepHZValue.riskStepHZAction.lowercased() == "profile" {
                        profileStepHZ
                    } else {
                        if !stepHZValue.riskStepHZQuestion.isEmpty {
                            Text(stepHZValue.riskStepHZQuestion)
                                .font(.hzBody)
                                .foregroundStyle(HZTheme.secondaryHZText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if stepHZValue.riskStepHZAllowsMultiple {
                            Text("可以多选")
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.tertiaryHZText)
                        }
                        VStack(spacing: 10) {
                            ForEach(Array(stepHZValue.riskStepHZOptions.enumerated()), id: \.offset) { pairHZValue in
                                optionButtonHZ(stepHZValue: stepHZValue, optionIndexHZValue: pairHZValue.offset, optionHZValue: pairHZValue.element)
                            }
                        }
                        if let hintHZValue = selectedHintHZValue(stepHZValue: stepHZValue) {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(HZTheme.accentHZOrange)
                                Text(hintHZValue)
                                    .font(.hzFootnote)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(12)
                            .background(HZTheme.accentHZOrange.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        if !stepHZValue.riskStepHZKnowledgeHint.isEmpty {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundStyle(HZTheme.accentHZBlue)
                                Text(stepHZValue.riskStepHZKnowledgeHint)
                                    .font(.hzFootnote)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(12)
                            .background(HZTheme.accentHZBlue.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            HStack(spacing: 10) {
                if stepIndexHZValue > 0 {
                    Button("上一步") {
                        withAnimation(.easeInOut(duration: 0.2)) { stepIndexHZValue -= 1 }
                    }
                    .buttonStyle(HZSecondaryButtonStyle())
                }
                Button(stepIndexHZValue == stepsHZValue.count - 1 ? "查看结果" : "继续") {
                    advanceHZ()
                }
                .buttonStyle(HZPrimaryButtonStyle(enabledHZValue: canAdvanceHZ(stepHZValue: stepHZValue)))
                .disabled(!canAdvanceHZ(stepHZValue: stepHZValue) || isSavingHZValue)
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 12)
            .background(HZTheme.pageHZBackground.opacity(0.98).ignoresSafeArea(edges: .bottom))
        }
    }

    private func optionButtonHZ(stepHZValue: RiskStepHZContent, optionIndexHZValue: Int, optionHZValue: RiskOptionHZContent) -> some View {
        let selectedHZValue = selectedOptionsHZValue[stepIndexHZValue].contains(optionIndexHZValue)
        return Button {
            if stepHZValue.riskStepHZAllowsMultiple {
                if selectedHZValue {
                    selectedOptionsHZValue[stepIndexHZValue].remove(optionIndexHZValue)
                } else {
                    selectedOptionsHZValue[stepIndexHZValue].insert(optionIndexHZValue)
                }
            } else {
                selectedOptionsHZValue[stepIndexHZValue] = [optionIndexHZValue]
            }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: selectedHZValue ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(selectedHZValue ? HZTheme.accentHZRed : HZTheme.secondaryHZSurface)
                VStack(alignment: .leading, spacing: 3) {
                    Text(optionHZValue.riskOptionHZText)
                        .font(.hzBody)
                        .foregroundStyle(HZTheme.primaryHZText)
                    if selectedHZValue, !optionHZValue.riskOptionHZHint.isEmpty {
                        Text(optionHZValue.riskOptionHZHint)
                            .font(.hzCaption)
                            .foregroundStyle(HZTheme.secondaryHZText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer()
            }
            .padding(14)
            .background(HZTheme.cardHZBackground)
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .stroke(selectedHZValue ? HZTheme.accentHZRed : Color.clear, lineWidth: 1.2)
            )
        }
        .buttonStyle(.plain)
    }

    private var profileStepHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 10) {
                Text("风险测试会结合你的性别、年龄与身体资料进行估计。")
                    .font(.hzSubheadline)
                    .foregroundStyle(HZTheme.secondaryHZText)
                HStack {
                    profileValueHZ(titleHZValue: "性别", valueHZValue: storeHZValue.profileHZValue.profileHZSex.displayHZName)
                    Divider().frame(height: 26)
                    profileValueHZ(titleHZValue: "年龄", valueHZValue: storeHZValue.profileHZValue.profileHZAge.map { "\($0) 岁" } ?? "未填写")
                    Divider().frame(height: 26)
                    profileValueHZ(titleHZValue: "身高", valueHZValue: storeHZValue.profileHZValue.profileHZHeightCm.map { String(format: "%.0f cm", $0) } ?? "未填写")
                    Divider().frame(height: 26)
                    profileValueHZ(titleHZValue: "体重", valueHZValue: storeHZValue.profileHZValue.profileHZWeightKg.map { String(format: "%.0f kg", $0) } ?? "未填写")
                }
                if !storeHZValue.profileHZValue.profileHZIsComplete {
                    Text("资料不完整时，部分风险因素无法纳入计算，结果仅供参考。")
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.accentHZOrange)
                }
            }
        }
    }

    private func profileValueHZ(titleHZValue: String, valueHZValue: String) -> some View {
        VStack(spacing: 2) {
            Text(titleHZValue).font(.hzCaption2).foregroundStyle(HZTheme.secondaryHZText)
            Text(valueHZValue).font(.hzCaption.weight(.semibold)).foregroundStyle(HZTheme.primaryHZText)
        }
        .frame(maxWidth: .infinity)
    }

    private func selectedHintHZValue(stepHZValue: RiskStepHZContent) -> String? {
        for indexHZValue in selectedOptionsHZValue[stepIndexHZValue] {
            if stepHZValue.riskStepHZOptions.indices.contains(indexHZValue),
               !stepHZValue.riskStepHZOptions[indexHZValue].riskOptionHZHint.isEmpty {
                return stepHZValue.riskStepHZOptions[indexHZValue].riskOptionHZHint
            }
        }
        return nil
    }

    private func canAdvanceHZ(stepHZValue: RiskStepHZContent) -> Bool {
        if stepHZValue.riskStepHZAction.lowercased() == "profile" { return true }
        return !selectedOptionsHZValue[stepIndexHZValue].isEmpty
    }

    private func advanceHZ() {
        guard let riskHZValue else { return }
        if stepIndexHZValue < stepsHZValue.count - 1 {
            withAnimation(.easeInOut(duration: 0.2)) { stepIndexHZValue += 1 }
        } else {
            finishHZ(riskHZValue: riskHZValue)
        }
    }

    private func finishHZ(riskHZValue: RiskTestHZContent) {
        var mainScoreHZValue = 0
        var extraScoreHZValue = 0
        for (indexHZValue, stepHZValue) in stepsHZValue.enumerated() {
            for optionIndexHZValue in selectedOptionsHZValue[indexHZValue] where stepHZValue.riskStepHZOptions.indices.contains(optionIndexHZValue) {
                mainScoreHZValue += stepHZValue.riskStepHZOptions[optionIndexHZValue].riskOptionHZScore
                extraScoreHZValue += stepHZValue.riskStepHZOptions[optionIndexHZValue].riskOptionHZExtra
            }
        }
        let totalScoreHZValue = mainScoreHZValue + extraScoreHZValue
        let levelHZValue = riskHZValue.riskTestHZLevels.first { totalScoreHZValue <= $0.riskLevelHZEnd } ?? riskHZValue.riskTestHZLevels.last
        guard let levelHZValue else { return }
        isSavingHZValue = true
        let recordHZValue = AssessmentResultHZRecord(
            assessmentHZID: UUID(), assessmentHZKind: .heartRiskHZKind, assessmentHZReferenceID: 0,
            assessmentHZTitle: riskHZValue.riskTestHZTitle, assessmentHZDate: Date(),
            assessmentHZScore: totalScoreHZValue, assessmentHZSecondaryScore: extraScoreHZValue,
            assessmentHZLevelTitle: levelHZValue.riskLevelHZTitle, assessmentHZLevelDetail: levelHZValue.riskLevelHZDescription,
            assessmentHZProgressVisible: true
        )
        Task {
            defer { isSavingHZValue = false }
            do {
                _ = try await storeHZValue.applyHZ(.saveAssessmentHZRecord(recordHZValue))
                resultHZValue = HeartRiskResultHZ(
                    levelHZValue: levelHZValue.riskLevelHZTitle,
                    descriptionHZValue: levelHZValue.riskLevelHZDescription,
                    scoreHZValue: totalScoreHZValue
                )
            } catch {
                errorHZValue = error.localizedDescription
            }
        }
    }

    private func resultViewHZ(_ resultHZValue: HeartRiskResultHZ) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                ZStack {
                    Circle().fill(HZTheme.heartHZRed.opacity(0.12)).frame(width: 130, height: 130)
                    Image(systemName: "heart.text.square.fill")
                        .font(.system(size: 58))
                        .foregroundStyle(HZTheme.heartHZRed)
                }
                Text(resultHZValue.levelHZValue)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(HZTheme.primaryHZText)
                Text("风险评分：\(resultHZValue.scoreHZValue)")
                    .font(.hzSubheadline.weight(.semibold))
                    .foregroundStyle(HZTheme.accentHZRed)
                Text(resultHZValue.descriptionHZValue)
                    .font(.hzBody)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text("本测试不能替代医疗诊断或建议。如果你担心自己的心脏，或正在经历持续、急性的症状，请咨询医生。")
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.tertiaryHZText)
                    .multilineTextAlignment(.center)
                    .padding(14)
                    .background(HZTheme.placeholderHZSurface.opacity(0.6))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                Button("完成") { dismissHZValue() }
                    .buttonStyle(HZPrimaryButtonStyle())
            }
            .padding(24)
        }
    }
}

struct HeartRiskResultHZ {
    let levelHZValue: String
    let descriptionHZValue: String
    let scoreHZValue: Int
}
