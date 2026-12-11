// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI
import SafariServices

struct SafariViewHZ: UIViewControllerRepresentable {
    typealias UIViewControllerType = SFSafariViewController

    let urlHZValue: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controllerHZValue = SFSafariViewController(url: urlHZValue)
        controllerHZValue.preferredControlTintColor = UIColor(HZTheme.accentHZRed)
        return controllerHZValue
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

struct OnboardingHZFlowView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var notificationHZValue: NotificationHZManager
    @State private var pageHZValue = 0
    @State private var draftHZValue = ProfileDraftHZ()
    @State private var showPrivacyHZValue = false
    @State private var showTermsHZValue = false
    @State private var isFinishingHZValue = false
    @State private var finishErrorHZValue: String?
    @State private var skippedProfileHZValue = false

    private let totalPagesHZValue = 3

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [HZTheme.pageHZBackground, HZTheme.accentHZRed.opacity(0.08), HZTheme.accentHZBlue.opacity(0.10)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    if pageHZValue > 0 {
                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) { pageHZValue -= 1 }
                            Task { await storeHZValue.advanceOnboardingHZ(to: pageHZValue == 0 ? .welcomeHZStage : .profileHZStage) }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(HZTheme.primaryHZText)
                                .frame(width: 40, height: 40)
                                .background(HZTheme.cardHZBackground)
                                .clipShape(Circle())
                        }
                        .accessibilityIdentifier("onboardingBack")
                    }
                    Spacer()
                    HStack(spacing: 6) {
                        ForEach(0..<totalPagesHZValue, id: \.self) { indexHZValue in
                            Capsule()
                                .fill(indexHZValue == pageHZValue ? HZTheme.heartHZRed : HZTheme.secondaryHZSurface)
                                .frame(width: indexHZValue == pageHZValue ? 22 : 7, height: 7)
                                .animation(.easeInOut(duration: 0.25), value: pageHZValue)
                        }
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)

                TabView(selection: $pageHZValue) {
                    welcomePageHZ.tag(0)
                    profilePageHZ.tag(1)
                    notificationPageHZ.tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.25), value: pageHZValue)
            }
        }
        .sheet(isPresented: $showPrivacyHZValue) {
            SafariViewHZ(urlHZValue: SubscriptionHZConfig.privacyURLHZ).ignoresSafeArea()
        }
        .sheet(isPresented: $showTermsHZValue) {
            NavigationStack {
                LegalTextHZView(titleHZValue: "服务条款", textHZValue: Self.termsHZText)
            }
        }
        .onAppear {
            switch storeHZValue.snapshotHZValue.onboardingHZValue.onboardingHZStage {
            case .welcomeHZStage: pageHZValue = 0
            case .profileHZStage: pageHZValue = 1
            case .notificationHZStage: pageHZValue = 2
            case .finishedHZStage: pageHZValue = 2
            }
            draftHZValue = ProfileDraftHZ(profileHZValue: storeHZValue.profileHZValue)
        }
        .onChange(of: pageHZValue) { newValueHZValue in
            let stageHZValue: OnboardingHZStage = newValueHZValue == 0 ? .welcomeHZStage : newValueHZValue == 1 ? .profileHZStage : .notificationHZStage
            Task { await storeHZValue.advanceOnboardingHZ(to: stageHZValue) }
        }
        .alert("无法完成引导", isPresented: Binding(
            get: { finishErrorHZValue != nil },
            set: { if !$0 { finishErrorHZValue = nil } }
        )) {
            Button("好", role: .cancel) { finishErrorHZValue = nil }
        } message: {
            Text(finishErrorHZValue ?? "")
        }
    }

    private var welcomePageHZ: some View {
        ScrollView {
            VStack(spacing: 20) {
                Spacer(minLength: 12)
                ZStack {
                    Circle()
                        .fill(HZTheme.accentHZRed.opacity(0.10))
                        .frame(width: 228, height: 228)
                    Circle()
                        .stroke(HZTheme.accentHZRed.opacity(0.18), lineWidth: 14)
                        .frame(width: 190, height: 190)
                    Image(systemName: "heart.fill")
                        .font(.system(size: 96, weight: .regular))
                        .foregroundStyle(
                            LinearGradient(colors: [HZTheme.heartHZRed, HZTheme.backgroundHZBlue], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .shadow(color: HZTheme.heartHZRed.opacity(0.24), radius: 24, y: 8)
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(HZTheme.primaryHZText.opacity(0.78))
                        .offset(y: 62)
                }
                .padding(.top, 6)

                VStack(spacing: 10) {
                    Text("更懂你的心跳")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(HZTheme.primaryHZText)
                        .multilineTextAlignment(.center)
                    Text("用手指按住后置摄像头，25 秒获得心率、HRV、压力与能量等健康指标。")
                        .font(.hzBody)
                        .foregroundStyle(HZTheme.secondaryHZText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }

                HStack(spacing: 14) {
                    featureBadgeHZ(symbolHZValue: "camera.fill", titleHZValue: "相机测量")
                    featureBadgeHZ(symbolHZValue: "heart.text.square.fill", titleHZValue: "个性解读")
                    featureBadgeHZ(symbolHZValue: "chart.xyaxis.line", titleHZValue: "趋势记录")
                }
                .padding(.top, 4)

                Spacer(minLength: 12)
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) { pageHZValue = 1 }
                } label: {
                    Text("继续")
                }
                .buttonStyle(HZPrimaryButtonStyle())
                .accessibilityIdentifier("onboardingContinue")

                policyLineHZ
                    .padding(.bottom, 18)
            }
            .padding(.horizontal, 22)
        }
    }

    private func featureBadgeHZ(symbolHZValue: String, titleHZValue: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: symbolHZValue)
                .font(.system(size: 20))
                .foregroundStyle(HZTheme.accentHZRed)
            Text(titleHZValue)
                .font(.hzCaption)
                .foregroundStyle(HZTheme.secondaryHZText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(HZTheme.cardHZBackground.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var policyLineHZ: some View {
        VStack(spacing: 4) {
            Text("继续即表示你同意")
                .font(.hzFootnote)
                .foregroundStyle(HZTheme.secondaryHZText)
            HStack(spacing: 4) {
                Button("服务条款") { showTermsHZValue = true }
                Text("和")
                Button("隐私政策") { showPrivacyHZValue = true }
            }
            .font(.hzFootnote)
            .foregroundStyle(HZTheme.accentHZBlue)
        }
        .multilineTextAlignment(.center)
        .padding(.top, 6)
    }

    private var profilePageHZ: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("为了给出更准确的分档与解读")
                        .font(.system(size: 27, weight: .bold, design: .rounded))
                        .foregroundStyle(HZTheme.primaryHZText)
                        .padding(.top, 16)
                    Text("性别、年龄、身高与体重只用于计算个人健康指标，保存在本机。")
                        .font(.hzSubheadline)
                        .foregroundStyle(HZTheme.secondaryHZText)
                    ProfileWheelFormHZ(draftHZValue: $draftHZValue, showsHeaderHZValue: false)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 24)
            }
            bottomActionsHZ {
                Button("稍后") {
                    skippedProfileHZValue = true
                    withAnimation(.easeInOut(duration: 0.25)) { pageHZValue = 2 }
                }
                .buttonStyle(HZSecondaryButtonStyle())
                .accessibilityIdentifier("onboardingLater")

                Button("继续") {
                    skippedProfileHZValue = false
                    withAnimation(.easeInOut(duration: 0.25)) { pageHZValue = 2 }
                }
                .buttonStyle(HZPrimaryButtonStyle(enabledHZValue: draftHZValue.isCompleteHZ))
                .disabled(!draftHZValue.isCompleteHZ)
                .accessibilityIdentifier("onboardingProfileContinue")
            }
        }
    }

    private var notificationPageHZ: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 30)
            ZStack {
                Circle()
                    .fill(HZTheme.accentHZBlue.opacity(0.16))
                    .frame(width: 150, height: 150)
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(HZTheme.heartHZRed)
            }
            Text("开启通知")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(HZTheme.primaryHZText)
            Text("按时测量、完成习惯与计划，不错过每一个关照自己的时刻。我们只申请提醒与声音权限。")
                .font(.hzBody)
                .foregroundStyle(HZTheme.secondaryHZText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Spacer()
            VStack(spacing: 10) {
                Button {
                    Task {
                        let grantedHZValue = await notificationHZValue.requestAuthorizationHZ()
                        if grantedHZValue {
                            await notificationHZValue.scheduleDailyReminderHZ(hourHZValue: 9, minuteHZValue: 0)
                        }
                        finishOnboardingHZ(profileHZValue: finalProfileHZ)
                    }
                } label: {
                    if isFinishingHZValue { ProgressView().tint(.white) } else { Text("开启通知") }
                }
                .buttonStyle(HZPrimaryButtonStyle())
                .disabled(isFinishingHZValue)
                .accessibilityIdentifier("onboardingAllowNotifications")

                Button("跳过") {
                    finishOnboardingHZ(profileHZValue: finalProfileHZ)
                }
                .buttonStyle(HZSecondaryButtonStyle())
                .disabled(isFinishingHZValue)
                .accessibilityIdentifier("onboardingSkipNotifications")
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
        }
        .padding(.horizontal, 22)
    }

    private func bottomActionsHZ<ContentHZ: View>(@ViewBuilder contentHZ: () -> ContentHZ) -> some View {
        VStack(spacing: 10) {
            contentHZ()
        }
        .padding(.horizontal, 22)
        .padding(.top, 12)
        .padding(.bottom, 20)
        .background(HZTheme.pageHZBackground.opacity(0.96).ignoresSafeArea(edges: .bottom))
    }

    private var finalProfileHZ: ProfileHZValue {
        if skippedProfileHZValue {
            var emptyHZValue = ProfileHZValue.defaultHZValue()
            emptyHZValue.profileHZHealthKitRequested = storeHZValue.profileHZValue.profileHZHealthKitRequested
            return emptyHZValue
        }
        return draftHZValue.profileHZValue(healthKitRequestedHZValue: storeHZValue.profileHZValue.profileHZHealthKitRequested)
    }

    private func finishOnboardingHZ(profileHZValue: ProfileHZValue) {
        guard !isFinishingHZValue else { return }
        isFinishingHZValue = true
        Task {
            defer { isFinishingHZValue = false }
            do {
                try await storeHZValue.completeOnboardingHZ(profileHZValue: profileHZValue)
            } catch {
                finishErrorHZValue = error.localizedDescription
            }
        }
    }

    static let termsHZText = """
    欢迎使用脉迹。本服务条款用于说明你使用本应用时的权利与责任。

    1. 健康免责声明
    脉迹提供的测量结果、分档与文章内容仅用于日常健康参考，不构成医疗诊断、治疗建议或急救指导。如有持续或急性不适，请及时咨询专业医生。

    2. 数据与隐私
    测量记录、个人资料与习惯数据默认保存在本机。你可以在设置中清除全部本地数据。相机画面仅在本机处理，不会上传。

    3. 订阅
    订阅由 App Store 处理，可随时在系统账户设置中管理或取消。恢复购买入口位于设置页。

    4. 使用规范
    请勿利用本应用从事违法活动，或以任何方式干扰应用正常运行。

    5. 联系我们
    如需帮助，请通过 App Store 产品页面的支持渠道联系我们。
    """
}

struct LegalTextHZView: View {
    let titleHZValue: String
    let textHZValue: String
    @Environment(\.dismiss) private var dismissHZValue

    var body: some View {
        ScrollView {
            Text(textHZValue)
                .font(.hzBody)
                .foregroundStyle(HZTheme.primaryHZText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle(titleHZValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("关闭") { dismissHZValue() }
            }
        }
    }
}
