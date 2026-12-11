// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI
import SafariServices
import StoreKit

struct SettingsHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var subscriptionHZValue: SubscriptionHZManager
    @EnvironmentObject private var healthKitHZValue: HealthKitHZManager
    @EnvironmentObject private var notificationHZValue: NotificationHZManager
    @EnvironmentObject private var paywallHZValue: PaywallHZCoordinator
    @Environment(\.dismiss) private var dismissHZValue

    @State private var showHealthGuideHZValue = false
    @State private var showWidgetGuideHZValue = false
    @State private var showWidgetSheetHZValue = false
    @State private var showAboutHZValue = false
    @State private var showFAQHZValue = false
    @State private var showSupportHZValue = false
    @State private var showPrivacyTextHZValue = false
    @State private var showTermsHZValue = false
    @State private var showPrivacySafariHZValue = false
    @State private var showClearConfirmHZValue = false
    @State private var restoreMessageHZValue: String?
    @State private var shareHZValue = false
    @State private var showProfileEditorHZValue = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                healthGroupHZ
                preferenceGroupHZ
                featuresGroupHZ
                commerceGroupHZ
                dataGroupHZ
                Text("脉迹 \(appVersionHZ) (\(appBuildHZ))")
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.tertiaryHZText)
                    .padding(.top, 6)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 26)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("关闭") { dismissHZValue() }
                    .foregroundStyle(HZTheme.accentHZRed)
            }
        }
        .navigationDestination(isPresented: $showProfileEditorHZValue) {
            ProfileEditorHZView()
        }
        .sheet(isPresented: $showHealthGuideHZValue) {
            HealthAccessGuideHZView()
        }
        .sheet(isPresented: $showWidgetSheetHZValue) {
            WidgetGuideHZView()
        }
        .sheet(isPresented: $showAboutHZValue) {
            NavigationStack { AboutHZView() }
        }
        .sheet(isPresented: $showFAQHZValue) {
            NavigationStack { FAQHZView() }
        }
        .sheet(isPresented: $showSupportHZValue) {
            NavigationStack { SupportHZView() }
        }
        .sheet(isPresented: $showPrivacySafariHZValue) {
            SafariViewHZ(urlHZValue: SubscriptionHZConfig.privacyURLHZ).ignoresSafeArea()
        }
        .sheet(isPresented: $showTermsHZValue) {
            NavigationStack { LegalTextHZView(titleHZValue: "服务条款", textHZValue: OnboardingHZFlowView.termsHZText) }
        }
        .sheet(isPresented: $showPrivacyTextHZValue) {
            NavigationStack { PrivacyTextHZView() }
        }
        .sheet(isPresented: $shareHZValue) {
            HZShareSheetHZ(itemsHZValue: [shareTextHZ])
        }
        .alert("提示", isPresented: Binding(
            get: { restoreMessageHZValue != nil },
            set: { if !$0 { restoreMessageHZValue = nil } }
        )) {
            Button("好", role: .cancel) { restoreMessageHZValue = nil }
        } message: {
            Text(restoreMessageHZValue ?? "")
        }
        .confirmationDialog("清除本地数据？", isPresented: $showClearConfirmHZValue, titleVisibility: .visible) {
            Button("清除全部本地数据", role: .destructive) {
                Task {
                    do {
                        try await storeHZValue.clearAllDataHZ()
                        restoreMessageHZValue = "本地数据已清除。健康 App 中已写入的数据不会被删除。"
                    } catch {
                        restoreMessageHZValue = error.localizedDescription
                    }
                }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("这会删除测量记录、个人档案、习惯、自爱计划与测评结果，但不会删除健康 App 中已写入的数据。")
        }
        .accessibilityIdentifier("settingsScreen")
    }

    private var healthGroupHZ: some View {
        HZSettingsGroupHZ(titleHZValue: "健康") {
            HZSettingsRowHZ(symbolHZValue: "heart.text.square.fill", titleHZValue: "健康 App", subtitleHZValue: healthKitHZValue.statusHZMessage) {
                Task {
                    await healthKitHZValue.requestAuthorizationHZ()
                }
            }
            HZSettingsRowHZ(symbolHZValue: "checkmark.shield.fill", titleHZValue: "授予健康 App 访问权限", subtitleHZValue: "读取睡眠、步数与活动能量，写入心率") {
                if storeHZValue.profileHZValue.profileHZHealthKitRequested {
                    showHealthGuideHZValue = true
                } else {
                    Task { await healthKitHZValue.requestAuthorizationHZ() }
                }
            }
            HZSettingsRowHZ(symbolHZValue: "person.fill", titleHZValue: "个人资料", subtitleHZValue: profileSubtitleHZ) {
                showProfileEditorHZValue = true
            }
            HZSettingsRowHZ(symbolHZValue: "ruler.fill", titleHZValue: "单位", subtitleHZValue: storeHZValue.profileHZValue.profileHUsesMetric ? "公制（kg, cm）" : "英制（lb, ft）") {
                showProfileEditorHZValue = true
            }
            HZSettingsRowHZ(symbolHZValue: "bell.fill", titleHZValue: "通知提醒", subtitleHZValue: notificationHZValue.authorizationStatusHZ == "authorized" ? "已开启" : "未开启", showsDividerHZValue: false) {
                Task {
                    let grantedHZValue = await notificationHZValue.requestAuthorizationHZ()
                    if grantedHZValue {
                        await notificationHZValue.scheduleDailyReminderHZ(hourHZValue: 9, minuteHZValue: 0)
                    } else if notificationHZValue.permissionDeniedHZ {
                        notificationHZValue.openSettingsHZ()
                    }
                }
            }
        }
    }

    private var preferenceGroupHZ: some View {
        HZSettingsGroupHZ(titleHZValue: "功能入口") {
            HZSettingsRowHZ(symbolHZValue: "checkmark.circle.fill", titleHZValue: "习惯追踪", subtitleHZValue: "建立每日小习惯") {
                showWidgetGuideHZValue = false
                showHabitFromSettingsHZ()
            }
            HZSettingsRowHZ(symbolHZValue: "heart.circle.fill", titleHZValue: "自爱计划", subtitleHZValue: "14 天自我关爱练习") {
                showLoveFromSettingsHZ()
            }
            HZSettingsRowHZ(symbolHZValue: "square.grid.2x2.fill", titleHZValue: "小组件", subtitleHZValue: "如何添加小组件", showsDividerHZValue: false) {
                showWidgetSheetHZValue = true
            }
        }
    }

    private var featuresGroupHZ: some View {
        HZSettingsGroupHZ(titleHZValue: "高级版") {
            HZSettingsRowHZ(symbolHZValue: "crown.fill", titleHZValue: storeHZValue.isPremiumHZValue ? "高级版已解锁" : "订阅高级版", subtitleHZValue: storeHZValue.isPremiumHZValue ? "感谢你的支持" : "解锁无限测量与全部功能") {
                paywallHZValue.presentHZ(.heartRateHZPosition)
            }
            HZSettingsRowHZ(symbolHZValue: "arrow.clockwise", titleHZValue: "恢复购买", subtitleHZValue: "恢复已购买的高级版") {
                Task {
                    let outcomeHZValue = await subscriptionHZValue.restoreHZ()
                    switch outcomeHZValue {
                    case .restoredHZ: restoreMessageHZValue = "已恢复你的订阅。"
                    case .emptyHZ: restoreMessageHZValue = "当前没有有效的订阅。"
                    case .failedHZ: restoreMessageHZValue = "无法恢复订阅"
                    }
                }
            }
            HZSettingsRowHZ(symbolHZValue: "doc.text", titleHZValue: "订阅条款", subtitleHZValue: "自动续订与取消说明", showsDividerHZValue: false) {
                showTermsHZValue = true
            }
        }
    }

    private var commerceGroupHZ: some View {
        HZSettingsGroupHZ(titleHZValue: "帮助与法务") {
            HZSettingsRowHZ(symbolHZValue: "questionmark.circle", titleHZValue: "常见问题", subtitleHZValue: "测量、数据与订阅问题") {
                showFAQHZValue = true
            }
            HZSettingsRowHZ(symbolHZValue: "hand.raised.fill", titleHZValue: "隐私政策", subtitleHZValue: "查看完整隐私政策") {
                showPrivacySafariHZValue = true
            }
            HZSettingsRowHZ(symbolHZValue: "shield.lefthalf.filled", titleHZValue: "隐私保护说明", subtitleHZValue: "我们如何收集与保护数据") {
                showPrivacyTextHZValue = true
            }
            HZSettingsRowHZ(symbolHZValue: "doc.plaintext", titleHZValue: "服务条款", subtitleHZValue: "使用本应用即表示同意") {
                showTermsHZValue = true
            }
            HZSettingsRowHZ(symbolHZValue: "envelope.fill", titleHZValue: "支持", subtitleHZValue: "联系我们") {
                showSupportHZValue = true
            }
            HZSettingsRowHZ(symbolHZValue: "info.circle.fill", titleHZValue: "关于脉迹", subtitleHZValue: "版本与联系方式", showsDividerHZValue: false) {
                showAboutHZValue = true
            }
        }
    }

    private var dataGroupHZ: some View {
        HZSettingsGroupHZ(titleHZValue: "数据") {
            HZSettingsRowHZ(symbolHZValue: "square.and.arrow.up", titleHZValue: "分享脉迹", subtitleHZValue: "把健康习惯分享给朋友") {
                shareHZValue = true
            }
            HZSettingsRowHZ(symbolHZValue: "trash.fill", titleHZValue: "清除本地数据", subtitleHZValue: "删除本机保存的全部记录", destructiveHZValue: true, showsDividerHZValue: false) {
                showClearConfirmHZValue = true
            }
        }
    }

    private func showHabitFromSettingsHZ() {
        NotificationCenter.default.post(name: .settingsOpenHabitsHZ, object: nil)
        dismissHZValue()
    }

    private func showLoveFromSettingsHZ() {
        NotificationCenter.default.post(name: .settingsOpenLoveHZ, object: nil)
        dismissHZValue()
    }

    private var profileSubtitleHZ: String {
        let profileHZValue = storeHZValue.profileHZValue
        return "\(profileHZValue.profileHZSex.displayHZName) · \(profileHZValue.profileHZAge.map { "\($0) 岁" } ?? "年龄未填")"
    }

    private var appVersionHZ: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
    }

    private var appBuildHZ: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    }

    private var shareTextHZ: String {
        "和我一起用脉迹，关注心率与健康习惯。\(SubscriptionHZConfig.privacyURLHZ.absoluteString)?utm_source=app&iosver=\(UIDevice.current.systemVersion)&appver=\(appVersionHZ)"
    }
}

extension Notification.Name {
    static let settingsOpenHabitsHZ = Notification.Name("settingsOpenHabitsHZ")
    static let settingsOpenLoveHZ = Notification.Name("settingsOpenLoveHZ")
}

struct HZSettingsGroupHZ<ContentHZ: View>: View {
    let titleHZValue: String
    @ViewBuilder var contentHZ: () -> ContentHZ

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(titleHZValue)
                .font(.hzCaption.weight(.semibold))
                .foregroundStyle(HZTheme.secondaryHZText)
                .padding(.leading, 4)
            VStack(spacing: 0) {
                contentHZ()
            }
            .background(HZTheme.cardHZBackground)
            .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
        }
    }
}

struct HZSettingsRowHZ: View {
    var symbolHZValue: String
    let titleHZValue: String
    var subtitleHZValue: String?
    var destructiveHZValue: Bool = false
    var showsDividerHZValue: Bool = true
    let actionHZValue: () -> Void

    var body: some View {
        Button(action: actionHZValue) {
            HStack(spacing: 12) {
                Image(systemName: symbolHZValue)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(destructiveHZValue ? HZTheme.heartHZRed : HZTheme.accentHZRed)
                    .frame(width: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(titleHZValue)
                        .font(.hzBody)
                        .foregroundStyle(destructiveHZValue ? HZTheme.heartHZRed : HZTheme.primaryHZText)
                    if let subtitleHZValue {
                        Text(subtitleHZValue)
                            .font(.hzCaption)
                            .foregroundStyle(HZTheme.secondaryHZText)
                            .lineLimit(1)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(HZTheme.tertiaryHZText)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) {
                if showsDividerHZValue {
                    Rectangle()
                        .fill(HZTheme.secondaryHZSurface.opacity(0.35))
                        .frame(height: 0.7)
                        .padding(.leading, 52)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

struct ProfileEditorHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var healthKitHZValue: HealthKitHZManager
    @Environment(\.dismiss) private var dismissHZValue

    @State private var draftHZValue = ProfileDraftHZ()
    @State private var isSavingHZValue = false
    @State private var errorHZValue: String?
    @State private var didLoadHZValue = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("资料仅用于计算你的健康指标，保存在本机。")
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.secondaryHZText)
                ProfileWheelFormHZ(draftHZValue: $draftHZValue, showsHeaderHZValue: false)
                Button {
                    saveHZ()
                } label: {
                    if isSavingHZValue { ProgressView().tint(.white) } else { Text("保存") }
                }
                .buttonStyle(HZPrimaryButtonStyle())
                .disabled(isSavingHZValue)
                if let errorHZValue {
                    Text(errorHZValue)
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.heartHZRed)
                }
            }
            .padding(18)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("个人资料")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("关闭") { dismissHZValue() }
            }
        }
        .onAppear {
            guard !didLoadHZValue else { return }
            didLoadHZValue = true
            draftHZValue = ProfileDraftHZ(profileHZValue: storeHZValue.profileHZValue)
        }
        .accessibilityIdentifier("profileEditorScreen")
    }

    private func saveHZ() {
        guard !isSavingHZValue else { return }
        isSavingHZValue = true
        let profileHZValue = draftHZValue.profileHZValue(healthKitRequestedHZValue: storeHZValue.profileHZValue.profileHZHealthKitRequested)
        Task {
            defer { isSavingHZValue = false }
            do {
                _ = try await storeHZValue.applyHZ(.updateProfileHZValue(profileHZValue))
                if let weightHZValue = profileHZValue.profileHZWeightKg {
                    await healthKitHZValue.writeBodyMassHZ(kilogramsHZValue: weightHZValue)
                }
                dismissHZValue()
            } catch {
                errorHZValue = error.localizedDescription
            }
        }
    }
}
