// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct HeartHealthHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue

    @State private var stepIndexHZValue = 0
    @State private var capturedPulsesHZValue: [Double?] = [nil, nil, nil]
    @State private var showCaptureHZValue = false
    @State private var captureRecordIndexHZValue = 0
    @State private var mentalAnswersHZValue: [Int?]
    @State private var countdownHZValue = 60
    @State private var countdownActiveHZValue = false
    @State private var countdownTimerHZValue: Timer?
    @State private var resultHZValue: HeartHealthResultHZ?
    @State private var isSavingHZValue = false
    @State private var errorHZValue: String?

    private var stepsHZValue: [RiskStepHZContent] { ContentHZRepository.testCatalogHZ?.testCatalogHZHeartHealth.heartHealthTestHZSteps ?? [] }
    private var mentalTestHZValue: TestHZContent? {
        ContentHZRepository.testCatalogHZ?.testCatalogHZTests.first { $0.testHZID == 100 }
    }

    init() {
        let mentalCountHZValue = ContentHZRepository.testCatalogHZ?.testCatalogHZTests.first { $0.testHZID == 100 }?.testHZQuestions.count ?? 10
        _mentalAnswersHZValue = State(initialValue: Array(repeating: nil, count: mentalCountHZValue))
    }

    var body: some View {
        Group {
            if let resultHZValue {
                resultViewHZ(resultHZValue)
            } else if stepsHZValue.isEmpty {
                Text("测试内容加载失败")
            } else {
                stepViewHZ
            }
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle(resultHZValue == nil ? "心脏健康测试" : "测试结果")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(resultHZValue != nil)
        .toolbar {
            if resultHZValue != nil {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismissHZValue() }
                }
            }
        }
        .fullScreenCover(isPresented: $showCaptureHZValue) {
            HeartRateCaptureSheetHZ { pulseHZValue in
                let recordIndexHZValue = captureRecordIndexHZValue
                capturedPulsesHZValue[recordIndexHZValue] = pulseHZValue
            }
        }
        .onDisappear { countdownTimerHZValue?.invalidate() }
        .alert("保存失败", isPresented: Binding(
            get: { errorHZValue != nil },
            set: { if !$0 { errorHZValue = nil } }
        )) {
            Button("好", role: .cancel) { errorHZValue = nil }
        } message: {
            Text(errorHZValue ?? "")
        }
        .accessibilityIdentifier("heartHealthScreen")
    }

    private var stepViewHZ: some View {
        let stepHZValue = stepsHZValue[min(stepIndexHZValue, stepsHZValue.count - 1)]
        let progressHZValue = Double(stepIndexHZValue + 1) / Double(stepsHZValue.count)
        return VStack(spacing: 0) {
            VStack(spacing: 8) {
                HStack {
                    Text("第 \(stepIndexHZValue + 1) / \(stepsHZValue.count) 步")
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.secondaryHZText)
                    Spacer()
                    HZBadgeHZ(textHZValue: actionTitleHZ(stepHZValue.riskStepHZAction), colorHZValue: HZTheme.accentHZGreen)
                }
                ProgressView(value: progressHZValue)
                    .tint(HZTheme.accentHZGreen)
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(stepHZValue.riskStepHZTitle)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(HZTheme.primaryHZText)
                    switch stepHZValue.riskStepHZAction.lowercased() {
                    case "recordheartrate":
                        recordHeartRateStepHZ
                    case "exercise":
                        exerciseStepHZ(stepHZValue)
                    case "wait":
                        waitStepHZ(stepHZValue)
                    case "mentalhealth":
                        mentalHealthStepHZ
                    default:
                        Text(stepHZValue.riskStepHZDetail)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            HStack(spacing: 10) {
                if stepIndexHZValue > 0 {
                    Button("上一步") {
                        countdownTimerHZValue?.invalidate()
                        countdownActiveHZValue = false
                        withAnimation(.easeInOut(duration: 0.2)) { stepIndexHZValue -= 1 }
                    }
                    .buttonStyle(HZSecondaryButtonStyle())
                }
                Button(stepIndexHZValue == stepsHZValue.count - 1 ? "查看结果" : "继续") {
                    advanceHZ()
                }
                .buttonStyle(HZPrimaryButtonStyle(enabledHZValue: canAdvanceHZ(stepHZValue)))
                .disabled(!canAdvanceHZ(stepHZValue) || isSavingHZValue)
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 12)
            .background(HZTheme.pageHZBackground.opacity(0.98).ignoresSafeArea(edges: .bottom))
        }
    }

    private var recordHeartRateStepHZ: some View {
        let recordIndexHZValue = pulseIndexHZ
        return VStack(spacing: 14) {
            HZCardHZ {
                VStack(spacing: 12) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 40))
                        .foregroundStyle(HZTheme.heartHZRed)
                    if let pulseHZValue = capturedPulsesHZValue[recordIndexHZValue] {
                        Text(String(format: "%.0f bpm", pulseHZValue))
                            .font(.system(size: 42, weight: .bold, design: .rounded).monospacedDigit())
                            .foregroundStyle(HZTheme.primaryHZText)
                        Button("重新测量") {
                            captureRecordIndexHZValue = recordIndexHZValue
                            showCaptureHZValue = true
                        }
                        .buttonStyle(HZSecondaryButtonStyle())
                    } else {
                        Text("使用相机完成一次约 25 秒的心率测量。")
                            .font(.hzSubheadline)
                            .foregroundStyle(HZTheme.secondaryHZText)
                            .multilineTextAlignment(.center)
                        Button("开始记录心率") {
                            captureRecordIndexHZValue = recordIndexHZValue
                            showCaptureHZValue = true
                        }
                        .buttonStyle(HZPrimaryButtonStyle())
                    }
                }
                .frame(maxWidth: .infinity)
            }
            if recordIndexHZValue == 1 {
                Text("运动后心率通常会高于静息心率；恢复速度是心血管健康的一个参考。")
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
            if recordIndexHZValue == 2 {
                Text("心率恢复 = 运动后心率 − 恢复期心率，差值越大通常表示恢复越好。")
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
    }

    private func exerciseStepHZ(_ stepHZValue: RiskStepHZContent) -> some View {
        HZCardHZ {
            VStack(spacing: 12) {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 42))
                    .foregroundStyle(HZTheme.accentHZGreen)
                Text(stepHZValue.riskStepHZDetail.isEmpty ? "完成 10 个深蹲。完成后点击“完成”测量脉搏。" : stepHZValue.riskStepHZDetail)
                    .font(.hzBody)
                    .foregroundStyle(HZTheme.primaryHZText)
                    .multilineTextAlignment(.center)
                Text("本页面不校验次数，请根据自身情况完成。")
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func waitStepHZ(_ stepHZValue: RiskStepHZContent) -> some View {
        HZCardHZ {
            VStack(spacing: 12) {
                ZStack {
                    Circle().stroke(HZTheme.ringHZTrack, lineWidth: 9).frame(width: 130, height: 130)
                    Circle()
                        .trim(from: 0, to: 1 - Double(countdownHZValue) / 60.0)
                        .stroke(HZTheme.accentHZGreen, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 130, height: 130)
                    Text("\(countdownHZValue)s")
                        .font(.system(size: 34, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(HZTheme.primaryHZText)
                }
                Text(stepHZValue.riskStepHZDetail.isEmpty ? "等待 1 分钟，然后再次测量脉搏。" : stepHZValue.riskStepHZDetail)
                    .font(.hzBody)
                    .foregroundStyle(HZTheme.primaryHZText)
                    .multilineTextAlignment(.center)
                if !countdownActiveHZValue {
                    Button(countdownHZValue < 60 ? "继续等待" : "开始 60 秒计时") {
                        startCountdownHZ()
                    }
                    .buttonStyle(HZPrimaryButtonStyle())
                } else {
                    Text("请保持放松，计时结束后自动继续。")
                        .font(.hzCaption)
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var mentalHealthStepHZ: some View {
        VStack(spacing: 10) {
            if let mentalTestHZValue {
                ForEach(Array(mentalTestHZValue.testHZQuestions.enumerated()), id: \.offset) { pairHZValue in
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(pairHZValue.offset + 1). \(pairHZValue.element.testQuestionHZText)")
                            .font(.hzSubheadline.weight(.semibold))
                            .foregroundStyle(HZTheme.primaryHZText)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(spacing: 8) {
                            ForEach(Array(pairHZValue.element.testQuestionHZAnswers.enumerated()), id: \.offset) { answerPairHZValue in
                                Button {
                                    mentalAnswersHZValue[pairHZValue.offset] = answerPairHZValue.element.testAnswerHZScore
                                } label: {
                                    Text(answerPairHZValue.element.testAnswerHZText)
                                        .font(.hzCaption.weight(.semibold))
                                        .foregroundStyle(mentalAnswersHZValue[pairHZValue.offset] == answerPairHZValue.element.testAnswerHZScore ? .white : HZTheme.secondaryHZText)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(mentalAnswersHZValue[pairHZValue.offset] == answerPairHZValue.element.testAnswerHZScore ? HZTheme.heartHZRed : HZTheme.placeholderHZSurface)
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(13)
                    .background(HZTheme.cardHZBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
    }

    private func actionTitleHZ(_ actionHZValue: String) -> String {
        switch actionHZValue.lowercased() {
        case "recordheartrate": return "记录心率"
        case "exercise": return "运动"
        case "wait": return "等待"
        case "mentalhealth": return "心理健康"
        case "profile": return "档案"
        default: return "测试"
        }
    }

    private var pulseIndexHZ: Int {
        switch stepIndexHZValue {
        case 0: 0
        case 2: 1
        case 4: 2
        default: 0
        }
    }

    private func canAdvanceHZ(_ stepHZValue: RiskStepHZContent) -> Bool {
        switch stepHZValue.riskStepHZAction.lowercased() {
        case "recordheartrate":
            return capturedPulsesHZValue[pulseIndexHZ] != nil
        case "wait":
            return countdownHZValue == 0
        case "mentalhealth":
            return mentalAnswersHZValue.allSatisfy { $0 != nil }
        default:
            return true
        }
    }

    private func advanceHZ() {
        if stepIndexHZValue < stepsHZValue.count - 1 {
            withAnimation(.easeInOut(duration: 0.2)) { stepIndexHZValue += 1 }
        } else {
            finishHZ()
        }
    }

    private func startCountdownHZ() {
        countdownActiveHZValue = true
        countdownTimerHZValue?.invalidate()
        countdownTimerHZValue = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            Task { @MainActor in
                if countdownHZValue > 0 {
                    countdownHZValue -= 1
                }
                if countdownHZValue == 0 {
                    countdownActiveHZValue = false
                    countdownTimerHZValue?.invalidate()
                }
            }
        }
        RunLoop.main.add(countdownTimerHZValue!, forMode: .common)
    }

    private func finishHZ() {
        guard let restingHZValue = capturedPulsesHZValue[0],
              let postExerciseHZValue = capturedPulsesHZValue[1],
              let recoveryHZValue = capturedPulsesHZValue[2] else {
            errorHZValue = "请完成三次心率记录"
            return
        }
        let recoveryDeltaHZValue = postExerciseHZValue - recoveryHZValue
        let mentalScoreHZValue = mentalAnswersHZValue.compactMap { $0 }.reduce(0, +)
        let levelHZValue: String
        let descriptionHZValue: String
        if recoveryDeltaHZValue >= 20 {
            levelHZValue = "恢复良好"
            descriptionHZValue = "运动后心率下降明显，心血管恢复反应较好。继续坚持规律运动，并注意逐渐增加强度。"
        } else if recoveryDeltaHZValue >= 10 {
            levelHZValue = "恢复一般"
            descriptionHZValue = "心率恢复处于一般水平。可以尝试增加有氧运动频率，并保证充足睡眠与水分。"
        } else {
            levelHZValue = "恢复较慢"
            descriptionHZValue = "运动后心率下降较慢，可能与体能水平、压力或疲劳有关。如持续出现不适，请咨询医生。"
        }
        isSavingHZValue = true
        let detailHZValue = "静息 \(Int(restingHZValue)) bpm · 运动后 \(Int(postExerciseHZValue)) bpm · 恢复期 \(Int(recoveryHZValue)) bpm · 心理健康得分 \(mentalScoreHZValue)"
        let recordHZValue = AssessmentResultHZRecord(
            assessmentHZID: UUID(), assessmentHZKind: .heartHealthHZKind, assessmentHZReferenceID: 0,
            assessmentHZTitle: "心脏健康测试", assessmentHZDate: Date(),
            assessmentHZScore: Int(recoveryDeltaHZValue), assessmentHZSecondaryScore: mentalScoreHZValue,
            assessmentHZLevelTitle: levelHZValue, assessmentHZLevelDetail: descriptionHZValue,
            assessmentHZProgressVisible: true
        )
        Task {
            defer { isSavingHZValue = false }
            do {
                _ = try await storeHZValue.applyHZ(.saveAssessmentHZRecord(recordHZValue))
                resultHZValue = HeartHealthResultHZ(
                    levelHZValue: levelHZValue,
                    descriptionHZValue: descriptionHZValue,
                    detailHZValue: detailHZValue,
                    restingHZValue: restingHZValue,
                    postExerciseHZValue: postExerciseHZValue,
                    recoveryHZValue: recoveryHZValue,
                    mentalScoreHZValue: mentalScoreHZValue
                )
            } catch {
                errorHZValue = error.localizedDescription
            }
        }
    }

    private func resultViewHZ(_ resultHZValue: HeartHealthResultHZ) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                ZStack {
                    Circle().fill(HZTheme.accentHZGreen.opacity(0.16)).frame(width: 130, height: 130)
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(HZTheme.accentHZGreen)
                }
                Text(resultHZValue.levelHZValue)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(HZTheme.primaryHZText)
                Text(resultHZValue.descriptionHZValue)
                    .font(.hzBody)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 8) {
                    resultRowHZ(titleHZValue: "静息心率", valueHZValue: "\(Int(resultHZValue.restingHZValue)) bpm")
                    resultRowHZ(titleHZValue: "运动后心率", valueHZValue: "\(Int(resultHZValue.postExerciseHZValue)) bpm")
                    resultRowHZ(titleHZValue: "恢复期心率", valueHZValue: "\(Int(resultHZValue.recoveryHZValue)) bpm")
                    resultRowHZ(titleHZValue: "心率恢复", valueHZValue: "\(Int(resultHZValue.postExerciseHZValue - resultHZValue.recoveryHZValue)) bpm")
                    resultRowHZ(titleHZValue: "心理健康得分", valueHZValue: "\(resultHZValue.mentalScoreHZValue)")
                }
                .padding(16)
                .background(HZTheme.cardHZBackground)
                .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
                Text("本测试不能替代医疗诊断。如运动中出现胸痛、眩晕或呼吸困难，请立即停止并就医。")
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.tertiaryHZText)
                    .multilineTextAlignment(.center)
                Button("完成") { dismissHZValue() }
                    .buttonStyle(HZPrimaryButtonStyle())
            }
            .padding(24)
        }
    }

    private func resultRowHZ(titleHZValue: String, valueHZValue: String) -> some View {
        HStack {
            Text(titleHZValue).font(.hzSubheadline).foregroundStyle(HZTheme.secondaryHZText)
            Spacer()
            Text(valueHZValue).font(.hzSubheadline.weight(.semibold)).foregroundStyle(HZTheme.primaryHZText)
        }
    }
}

struct HeartHealthResultHZ {
    let levelHZValue: String
    let descriptionHZValue: String
    let detailHZValue: String
    let restingHZValue: Double
    let postExerciseHZValue: Double
    let recoveryHZValue: Double
    let mentalScoreHZValue: Int
}

struct HeartRateCaptureSheetHZ: View {
    @Environment(\.dismiss) private var dismissHZValue
    @StateObject private var detectorHZValue = PPGCaptureHZService()
    @State private var didStartHZValue = false
    @State private var capturedPulseHZValue: Double?
    @State private var isCapturingHZValue = false

    let onCaptureHZValue: (Double) -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Spacer()
                ZStack {
                    Circle().stroke(Color.white.opacity(0.16), lineWidth: 9).frame(width: 210, height: 210)
                    Circle()
                        .trim(from: 0, to: detectorHZValue.progressHZ)
                        .stroke(HZTheme.heartHZRed, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 210, height: 210)
                    HZHeartHZ(activeHZValue: detectorHZValue.isBrightnessInBandHZ, sizeHZValue: 90)
                }
                Text(capturedPulseHZValue.map { String(format: "%.0f bpm", $0) } ?? (didStartHZValue ? detectorHZValue.phaseHZ.titleHZ : "准备测量心率"))
                    .font(.hzTitle2)
                    .foregroundStyle(.white)
                Text(didStartHZValue ? "保持手指不动，直到测量完成。" : "把食指放在后置摄像头上，轻触开始。")
                    .font(.hzSubheadline)
                    .foregroundStyle(.white.opacity(0.72))
                if capturedPulseHZValue == nil {
                    Button {
                        startCaptureHZ()
                    } label: {
                        Text(didStartHZValue ? "测量中…" : "开始测量")
                    }
                    .buttonStyle(HZPrimaryButtonStyle())
                    .disabled(isCapturingHZValue)
                    .padding(.horizontal, 30)
                } else {
                    Button("使用此结果") {
                        if let capturedPulseHZValue { onCaptureHZValue(capturedPulseHZValue) }
                        dismissHZValue()
                    }
                    .buttonStyle(HZPrimaryButtonStyle())
                    .padding(.horizontal, 30)
                    Button("重新测量") { startCaptureHZ() }
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
                if let errorHZValue = detectorHZValue.captureErrorHZ {
                    Text(errorHZValue.localizedDescription)
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.accentHZOrange)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .background(Color.black.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismissHZValue() }
                        .foregroundStyle(.white)
                }
            }
        }
        .onDisappear { detectorHZValue.stopHZ() }
    }

    private func startCaptureHZ() {
        capturedPulseHZValue = nil
        isCapturingHZValue = true
        didStartHZValue = true
        detectorHZValue.startHZ(modeHZValue: .fastHZMode) { inputHZValue in
            Task { @MainActor in
                isCapturingHZValue = false
                if let inputHZValue {
                    capturedPulseHZValue = inputHZValue.ppgHZPulse
                }
            }
        }
    }
}
