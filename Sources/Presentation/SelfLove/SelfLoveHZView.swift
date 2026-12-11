// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

enum SelfLovePhaseHZ {
    case emptyHZPhase
    case introHZPhase
    case questionnaireHZPhase
    case analysisHZPhase
    case readyHZPhase
    case calendarHZPhase
}

struct SelfLoveHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue

    @State private var phaseHZValue: SelfLovePhaseHZ = .emptyHZPhase
    @State private var questionIndexHZValue = 0
    @State private var answersHZValue = LoveAnswersHZRecord.defaultHZValue()
    @State private var analysisProgressHZValue: Double = 0
    @State private var isSavingHZValue = false
    @State private var errorHZValue: String?
    @State private var showRestartConfirmHZValue = false
    @State private var expandedDayHZValue: Int?

    private var programHZValue: LoveProgramHZRecord? { storeHZValue.snapshotHZValue.loveProgramHZValue }

    private let questionsHZ: [(String, [String], String)] = [
        ("你希望达成什么？", ["克服恐惧", "提升自信", "减轻焦虑", "变得更快乐"], "achieve"),
        ("今天你为自己做过什么美好的事吗？", ["当然", "还没有"], "nice"),
        ("你上一次称赞自己是什么时候？", ["上周", "上个月", "一个多月前", "不记得了"], "praise"),
        ("快乐对你来说有多重要？", ["非常重要", "比较重要", "不重要"], "importance")
    ]

    var body: some View {
        Group {
            switch phaseHZValue {
            case .emptyHZPhase:
                emptyViewHZ
            case .introHZPhase:
                introViewHZ
            case .questionnaireHZPhase:
                questionnaireViewHZ
            case .analysisHZPhase:
                analysisViewHZ
            case .readyHZPhase:
                readyViewHZ
            case .calendarHZPhase:
                calendarViewHZ
            }
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle(navigationTitleHZ)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if programHZValue != nil {
                phaseHZValue = .calendarHZPhase
            } else {
                phaseHZValue = .emptyHZPhase
            }
        }
        .alert("提示", isPresented: Binding(
            get: { errorHZValue != nil },
            set: { if !$0 { errorHZValue = nil } }
        )) {
            Button("好", role: .cancel) { errorHZValue = nil }
        } message: {
            Text(errorHZValue ?? "")
        }
        .confirmationDialog("重启计划？", isPresented: $showRestartConfirmHZValue, titleVisibility: .visible) {
            Button("重启计划", role: .destructive) { restartProgramHZ() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("重启会清除全部打卡进度，并从第 1 天重新开始。")
        }
        .accessibilityIdentifier("selfLoveScreen")
    }

    private var navigationTitleHZ: String {
        switch phaseHZValue {
        case .emptyHZPhase, .introHZPhase: "自爱计划"
        case .questionnaireHZPhase: "了解自己"
        case .analysisHZPhase: "正在分析"
        case .readyHZPhase: "准备好了"
        case .calendarHZPhase: "我的自爱计划"
        }
    }

    private var emptyViewHZ: some View {
        VStack(spacing: 18) {
            Spacer()
            ZStack {
                Circle().fill(HZTheme.accentHZRed.opacity(0.12)).frame(width: 190, height: 190)
                Image(systemName: "heart.text.square.fill")
                    .font(.system(size: 76))
                    .foregroundStyle(HZTheme.heartHZRed)
            }
            Text("培养好习惯")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(HZTheme.primaryHZText)
            Text("每天完成一点自我关爱的小挑战，成为更好的自己。")
                .font(.hzBody)
                .foregroundStyle(HZTheme.secondaryHZText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Button {
                withAnimation { phaseHZValue = .introHZPhase }
            } label: {
                HStack {
                    Image(systemName: "plus")
                    Text("新建 14 天计划")
                }
            }
            .buttonStyle(HZPrimaryButtonStyle())
            .padding(.horizontal, 30)
            .accessibilityIdentifier("startSelfLove")
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var introViewHZ: some View {
        ScrollView {
            VStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(LinearGradient(colors: [HZTheme.accentHZRed.opacity(0.22), HZTheme.accentHZBlue.opacity(0.18)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(height: 220)
                    Image(systemName: "sparkles")
                        .font(.system(size: 72))
                        .foregroundStyle(HZTheme.heartHZRed)
                }
                Text("用 14 天，练习好好爱自己")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(HZTheme.primaryHZText)
                    .multilineTextAlignment(.center)
                Text("每天 5 个简单的小挑战：从对自己说一句好话，到散步、阅读或给朋友发一条消息。完成一个小动作，就是向前一步。")
                    .font(.hzBody)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .multilineTextAlignment(.center)
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lock.shield.fill")
                        .foregroundStyle(HZTheme.accentHZGreen)
                    Text("你的回答与打卡记录只保存在本机。")
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
                .padding(12)
                .background(HZTheme.placeholderHZSurface.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                Button {
                    questionIndexHZValue = 0
                    phaseHZValue = .questionnaireHZPhase
                } label: {
                    Text("开始")
                }
                .buttonStyle(HZPrimaryButtonStyle())
                .accessibilityIdentifier("selfLoveIntroContinue")
            }
            .padding(20)
        }
    }

    private var questionnaireViewHZ: some View {
        VStack(spacing: 16) {
            HStack {
                Text("第 \(questionIndexHZValue + 1) / \(questionsHZ.count) 题")
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.secondaryHZText)
                Spacer()
                Text("\(Int(Double(questionIndexHZValue + 1) / Double(questionsHZ.count) * 100))%")
                    .font(.hzCaption.weight(.semibold))
                    .foregroundStyle(HZTheme.accentHZRed)
            }
            ProgressView(value: Double(questionIndexHZValue + 1) / Double(questionsHZ.count))
                .tint(HZTheme.accentHZRed)
            let questionHZValue = questionsHZ[questionIndexHZValue]
            Text(questionHZValue.0)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(HZTheme.primaryHZText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 12)
            VStack(spacing: 10) {
                ForEach(Array(questionHZValue.1.enumerated()), id: \.offset) { pairHZValue in
                    let optionHZValue = pairHZValue.element
                    Button {
                        setAnswerHZ(keyHZValue: questionHZValue.2, valueHZValue: optionHZValue)
                    } label: {
                        HStack {
                            Text(optionHZValue)
                                .font(.hzBody)
                                .foregroundStyle(HZTheme.primaryHZText)
                            Spacer()
                            Image(systemName: answerHZ(keyHZValue: questionHZValue.2) == optionHZValue ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(answerHZ(keyHZValue: questionHZValue.2) == optionHZValue ? HZTheme.accentHZRed : HZTheme.secondaryHZSurface)
                        }
                        .padding(15)
                        .background(HZTheme.cardHZBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("selfLoveOption_\(pairHZValue.offset)")
                }
            }
            Spacer()
            Button(questionIndexHZValue == questionsHZ.count - 1 ? "完成" : "下一题") {
                advanceQuestionHZ()
            }
            .buttonStyle(HZPrimaryButtonStyle(enabledHZValue: !answerHZ(keyHZValue: questionHZValue.2).isEmpty))
            .disabled(answerHZ(keyHZValue: questionHZValue.2).isEmpty)
            .accessibilityIdentifier("selfLoveQuestionNext")
        }
        .padding(20)
    }

    private var analysisViewHZ: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle().stroke(HZTheme.ringHZTrack, lineWidth: 12).frame(width: 170, height: 170)
                Circle()
                    .trim(from: 0, to: analysisProgressHZValue)
                    .stroke(HZTheme.heartHZRed, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 170, height: 170)
                Image(systemName: "heart.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(HZTheme.heartHZRed)
            }
            Text("请稍候")
                .font(.hzTitle2)
                .foregroundStyle(HZTheme.primaryHZText)
            Text("我们正在分析你的回答，为你定制 14 天自爱计划。")
                .font(.hzSubheadline)
                .foregroundStyle(HZTheme.secondaryHZText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Spacer()
        }
        .task {
            analysisProgressHZValue = 0
            let startHZValue = Date()
            while Date().timeIntervalSince(startHZValue) < 3 {
                try? await Task.sleep(for: .milliseconds(80))
                analysisProgressHZValue = min(Date().timeIntervalSince(startHZValue) / 3, 0.98)
            }
            analysisProgressHZValue = 1
            await createProgramHZ()
        }
    }

    private var readyViewHZ: some View {
        VStack(spacing: 18) {
            Spacer()
            ZStack {
                Circle().fill(HZTheme.accentHZGreen.opacity(0.15)).frame(width: 170, height: 170)
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 70))
                    .foregroundStyle(HZTheme.accentHZGreen)
            }
            Text("你的自爱计划准备好了！")
                .font(.system(size: 27, weight: .bold, design: .rounded))
                .foregroundStyle(HZTheme.primaryHZText)
                .multilineTextAlignment(.center)
            Text("每天完成小挑战，让自己多一点爱与被爱。")
                .font(.hzBody)
                .foregroundStyle(HZTheme.secondaryHZText)
                .multilineTextAlignment(.center)
            Button("开始吧！") {
                withAnimation { phaseHZValue = .calendarHZPhase }
            }
            .buttonStyle(HZPrimaryButtonStyle())
            .padding(.horizontal, 30)
            .accessibilityIdentifier("selfLoveReadyGo")
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var calendarViewHZ: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let programHZValue {
                    HZCardHZ {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("14 天自爱计划")
                                        .font(.hzHeadline)
                                        .foregroundStyle(HZTheme.primaryHZText)
                                    Text("\(HZFormatHZ.shortDateHZ(programHZValue.loveProgramHZStartDate)) – \(HZFormatHZ.shortDateHZ(programHZValue.loveProgramHZEndDate))")
                                        .font(.hzCaption)
                                        .foregroundStyle(HZTheme.secondaryHZText)
                                }
                                Spacer()
                                Text("\(completedChallengeCountHZ(programHZValue)) / 70")
                                    .font(.hzTitle3)
                                    .foregroundStyle(HZTheme.accentHZRed)
                            }
                            ProgressView(value: Double(completedChallengeCountHZ(programHZValue)) / 70)
                                .tint(HZTheme.accentHZRed)
                        }
                    }
                    if completedChallengeCountHZ(programHZValue) == 70 || isProgramEndedHZ(programHZValue) {
                        HZCardHZ {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("你的计划完成了！")
                                    .font(.hzTitle3)
                                    .foregroundStyle(HZTheme.primaryHZText)
                                Text("继续把这些小小的关爱带进每一天。")
                                    .font(.hzSubheadline)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                                Button("重启计划") { showRestartConfirmHZValue = true }
                                    .buttonStyle(HZCompactButtonStyle())
                            }
                        }
                    }
                    ForEach(1...14, id: \.self) { dayHZValue in
                        daySectionHZ(programHZValue, dayHZValue: dayHZValue)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
    }

    private func daySectionHZ(_ programHZValue: LoveProgramHZRecord, dayHZValue: Int) -> some View {
        let challengesHZValue = programHZValue.loveProgramHZChallenges.filter { $0.loveChallengeHZDay == dayHZValue }
        let isExpandedHZValue = expandedDayHZValue == nil || expandedDayHZValue == dayHZValue
        let isCurrentDayHZValue = currentProgramDayHZ(programHZValue) == dayHZValue
        return VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    expandedDayHZValue = isExpandedHZValue && expandedDayHZValue != nil ? dayHZValue : nil
                }
            } label: {
                HStack {
                    Text("第 \(dayHZValue) 天")
                        .font(.hzSubheadline.weight(.semibold))
                        .foregroundStyle(isCurrentDayHZValue ? HZTheme.heartHZRed : HZTheme.primaryHZText)
                    if isCurrentDayHZValue {
                        Text("今天")
                            .font(.hzCaption2.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(HZTheme.heartHZRed)
                            .clipShape(Capsule())
                    }
                    Spacer()
                    Text("\(challengesHZValue.filter(\.loveChallengeHZCompleted).count)/5")
                        .font(.hzCaption)
                        .foregroundStyle(HZTheme.secondaryHZText)
                    Image(systemName: isExpandedHZValue ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(HZTheme.tertiaryHZText)
                }
            }
            .buttonStyle(.plain)
            if isExpandedHZValue {
                ForEach(challengesHZValue) { challengeHZValue in
                    Button {
                        toggleChallengeHZ(programHZValue, challengeHZValue: challengeHZValue)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: challengeHZValue.loveChallengeHZCompleted ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 20))
                                .foregroundStyle(challengeHZValue.loveChallengeHZCompleted ? HZTheme.accentHZGreen : HZTheme.secondaryHZSurface)
                            Text(challengeHZValue.loveChallengeHZTitle)
                                .font(.hzSubheadline)
                                .foregroundStyle(challengeHZValue.loveChallengeHZCompleted ? HZTheme.secondaryHZText : HZTheme.primaryHZText)
                                .strikethrough(challengeHZValue.loveChallengeHZCompleted)
                                .multilineTextAlignment(.leading)
                            Spacer()
                        }
                        .padding(11)
                        .background(HZTheme.cardHZBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func answerHZ(keyHZValue: String) -> String {
        switch keyHZValue {
        case "achieve": answersHZValue.loveAnswerHZAchieve
        case "nice": answersHZValue.loveAnswerHZNiceThing
        case "praise": answersHZValue.loveAnswerHZLastPraise
        case "importance": answersHZValue.loveAnswerHZImportance
        default: ""
        }
    }

    private func setAnswerHZ(keyHZValue: String, valueHZValue: String) {
        switch keyHZValue {
        case "achieve": answersHZValue.loveAnswerHZAchieve = valueHZValue
        case "nice": answersHZValue.loveAnswerHZNiceThing = valueHZValue
        case "praise": answersHZValue.loveAnswerHZLastPraise = valueHZValue
        case "importance": answersHZValue.loveAnswerHZImportance = valueHZValue
        default: break
        }
    }

    private func advanceQuestionHZ() {
        if questionIndexHZValue < questionsHZ.count - 1 {
            questionIndexHZValue += 1
        } else {
            analysisProgressHZValue = 0
            phaseHZValue = .analysisHZPhase
        }
    }

    private func createProgramHZ() async {
        guard !isSavingHZValue else { return }
        isSavingHZValue = true
        defer { isSavingHZValue = false }
        let calendarHZValue = Calendar.current
        let startHZValue = calendarHZValue.startOfDay(for: Date())
        let challengesHZValue = makeChallengesHZ()
        let programHZValue = LoveProgramHZRecord(
            loveProgramHZID: UUID(),
            loveProgramHZStartDate: startHZValue,
            loveProgramHZEndDate: calendarHZValue.date(byAdding: .day, value: 13, to: startHZValue) ?? startHZValue,
            loveProgramHZActiveDays: 14,
            loveProgramHZShowsReadyPage: true,
            loveProgramHZChallenges: challengesHZValue
        )
        do {
            _ = try await storeHZValue.applyHZ(.saveLoveProgramHZRecord(programHZValue))
            _ = try await storeHZValue.applyHZ(.saveLoveAnswersHZRecord(answersHZValue))
            phaseHZValue = .readyHZPhase
        } catch {
            errorHZValue = error.localizedDescription
        }
    }

    private func makeChallengesHZ() -> [LoveChallengeHZRecord] {
        let contentHZValue = ContentHZRepository.loveChallengesHZ?.loveChallengesHZDys ?? []
        var resultHZValue: [LoveChallengeHZRecord] = []
        for (indexHZValue, dayHZValue) in contentHZValue.enumerated() {
            for challengeHZValue in dayHZValue.loveDayHZChallenges {
                resultHZValue.append(
                    LoveChallengeHZRecord(
                        loveChallengeHZID: UUID(),
                        loveChallengeHZTitle: challengeHZValue.loveChallengeTitleHZText,
                        loveChallengeHZDay: indexHZValue + 1,
                        loveChallengeHZCompleted: false
                    )
                )
            }
        }
        return resultHZValue
    }

    private func restartProgramHZ() {
        guard var programHZValue else { return }
        let calendarHZValue = Calendar.current
        let startHZValue = calendarHZValue.startOfDay(for: Date())
        programHZValue.loveProgramHZStartDate = startHZValue
        programHZValue.loveProgramHZEndDate = calendarHZValue.date(byAdding: .day, value: 13, to: startHZValue) ?? startHZValue
        programHZValue.loveProgramHZShowsReadyPage = true
        programHZValue.loveProgramHZChallenges = programHZValue.loveProgramHZChallenges.map {
            var challengeHZValue = $0
            challengeHZValue.loveChallengeHZCompleted = false
            return challengeHZValue
        }
        Task { await storeHZValue.applyQuietlyHZ(.saveLoveProgramHZRecord(programHZValue)) }
    }

    private func toggleChallengeHZ(_ programHZValue: LoveProgramHZRecord, challengeHZValue: LoveChallengeHZRecord) {
        guard var programHZValue = storeHZValue.snapshotHZValue.loveProgramHZValue else { return }
        if let indexHZValue = programHZValue.loveProgramHZChallenges.firstIndex(where: { $0.loveChallengeHZID == challengeHZValue.loveChallengeHZID }) {
            programHZValue.loveProgramHZChallenges[indexHZValue].loveChallengeHZCompleted.toggle()
        }
        Task { await storeHZValue.applyQuietlyHZ(.saveLoveProgramHZRecord(programHZValue)) }
    }

    private func completedChallengeCountHZ(_ programHZValue: LoveProgramHZRecord) -> Int {
        programHZValue.loveProgramHZChallenges.filter(\.loveChallengeHZCompleted).count
    }

    private func currentProgramDayHZ(_ programHZValue: LoveProgramHZRecord) -> Int {
        let daysHZValue = Calendar.current.dateComponents([.day], from: programHZValue.loveProgramHZStartDate, to: Calendar.current.startOfDay(for: Date())).day ?? 0
        return min(max(daysHZValue + 1, 1), 14)
    }

    private func isProgramEndedHZ(_ programHZValue: LoveProgramHZRecord) -> Bool {
        Date() > programHZValue.loveProgramHZEndDate.addingTimeInterval(86400)
    }
}
