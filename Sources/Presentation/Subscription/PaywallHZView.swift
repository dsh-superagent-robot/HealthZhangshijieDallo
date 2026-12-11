// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI
import StoreKit

struct PaywallHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var subscriptionHZValue: SubscriptionHZManager
    @Environment(\.dismiss) private var dismissHZValue

    let positionHZValue: PaywallPositionHZ

    @State private var selectedProductIDHZValue = SubscriptionHZConfig.yearlyProductIDHZ
    @State private var showSuccessHZValue = false
    @State private var showRetentionHZValue = false
    @State private var retentionLevelHZValue = 1
    @State private var messageHZValue: String?
    @State private var showTermsHZValue = false
    @State private var isRestoringHZValue = false
    @State private var didAppearHZValue = false

    private let benefitsHZ: [(String, String)] = [
        ("waveform.path.ecg", "无限次心率测量"),
        ("chart.xyaxis.line", "完整指标解读与历史趋势"),
        ("brain.head.profile", "全部心理与健康测试结果"),
        ("carrot.fill", "饮食计划与购物清单"),
        ("heart.circle.fill", "自爱计划与习惯追踪"),
        ("lock.open.fill", "解锁全部高级内容")
    ]

    var body: some View {
        ZStack {
            paywallBackgroundHZ
            if showSuccessHZValue {
                purchaseSuccessHZ
            } else if storeHZValue.isPremiumHZValue {
                alreadyPremiumHZ
            } else {
                paywallContentHZ
            }
            if showRetentionHZValue {
                retentionOverlayHZ
                    .transition(.opacity)
                    .zIndex(5)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: showRetentionHZValue)
        .animation(.easeInOut(duration: 0.3), value: showSuccessHZValue)
        .interactiveDismissDisabled()
        .sheet(isPresented: $showTermsHZValue) {
            NavigationStack { LegalTextHZView(titleHZValue: "订阅条款", textHZValue: subscriptionTermsHZ) }
        }
        .task {
            guard !didAppearHZValue else { return }
            didAppearHZValue = true
            if subscriptionHZValue.productsHZ.isEmpty {
                await subscriptionHZValue.loadProductsHZ()
            }
        }
        .alert("提示", isPresented: Binding(
            get: { messageHZValue != nil },
            set: { if !$0 { messageHZValue = nil } }
        )) {
            Button("好", role: .cancel) { messageHZValue = nil }
        } message: {
            Text(messageHZValue ?? "")
        }
        .accessibilityIdentifier("paywallScreen")
    }

    private var paywallBackgroundHZ: some View {
        LinearGradient(
            colors: [
                Color(red: 0.10, green: 0.11, blue: 0.23),
                Color(red: 0.29, green: 0.16, blue: 0.28),
                Color(red: 0.55, green: 0.18, blue: 0.24)
            ],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private var paywallContentHZ: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button {
                    closeTappedHZ()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(width: 34, height: 34)
                        .background(.white.opacity(0.14))
                        .clipShape(Circle())
                }
                .accessibilityIdentifier("closePaywall")
                .accessibilityLabel("关闭优惠")
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    VStack(spacing: 8) {
                        HStack(spacing: 6) {
                            Image(systemName: "crown.fill")
                                .foregroundStyle(HZTheme.accentHZOrange)
                            Text("脉迹高级版")
                                .font(.hzCaption.weight(.bold))
                                .tracking(1.2)
                                .foregroundStyle(HZTheme.accentHZOrange)
                        }
                        Text("把每一次心跳\n变成看得懂的健康")
                            .font(.system(size: 31, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(positionHZValue.benefitHZ)
                            .font(.hzSubheadline)
                            .foregroundStyle(.white.opacity(0.72))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 4)

                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(benefitsHZ.enumerated()), id: \.offset) { pairHZValue in
                            HStack(spacing: 10) {
                                Image(systemName: pairHZValue.element.0)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(HZTheme.accentHZOrange)
                                    .frame(width: 22)
                                Text(pairHZValue.element.1)
                                    .font(.hzSubheadline)
                                    .foregroundStyle(.white.opacity(0.9))
                                Spacer()
                            }
                        }
                    }
                    .padding(16)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    VStack(spacing: 10) {
                        planCardHZ(titleHZValue: "年度订阅", subtitleHZValue: "长期陪伴，平均每月更划算", productIDHZValue: SubscriptionHZConfig.yearlyProductIDHZ, badgeHZValue: "推荐")
                        planCardHZ(titleHZValue: "周订阅", subtitleHZValue: "灵活体验高级版", productIDHZValue: SubscriptionHZConfig.weeklyProductIDHZ, badgeHZValue: nil)
                    }

                    if subscriptionHZValue.productLoadHZFailed {
                        Text("商店商品暂时不可用，当前展示备用价格。请稍后重试。")
                            .font(.hzCaption)
                            .foregroundStyle(.white.opacity(0.65))
                            .multilineTextAlignment(.center)
                    }

                    Button {
                        purchaseHZ(productIDHZValue: selectedProductIDHZValue, isRetentionHZValue: false)
                    } label: {
                        HStack {
                            if subscriptionHZValue.isPurchasingHZ {
                                ProgressView().tint(.white)
                            } else {
                                Text("继续")
                            }
                        }
                    }
                    .buttonStyle(PremiumButtonStyleHZ())
                    .disabled(subscriptionHZValue.isPurchasingHZ)
                    .accessibilityIdentifier("subscribeButton")

                    HStack(spacing: 16) {
                        Button("恢复购买") {
                            Task {
                                isRestoringHZValue = true
                                let outcomeHZValue = await subscriptionHZValue.restoreHZ()
                                isRestoringHZValue = false
                                switch outcomeHZValue {
                                case .restoredHZ: messageHZValue = "已恢复你的订阅。"
                                case .emptyHZ: messageHZValue = "未找到可恢复的订阅"
                                case .failedHZ: messageHZValue = "无法恢复订阅"
                                }
                            }
                        }
                        .disabled(isRestoringHZValue)
                        Button("订阅条款") { showTermsHZValue = true }
                    }
                    .font(.hzCaption)
                    .foregroundStyle(.white.opacity(0.68))

                    Text("订阅会自动续订，可随时在 Apple 账户设置中取消。当前价格来自 App Store。")
                        .font(.hzCaption2)
                        .foregroundStyle(.white.opacity(0.48))
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 20)
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private func planCardHZ(titleHZValue: String, subtitleHZValue: String, productIDHZValue: String, badgeHZValue: String?) -> some View {
        let selectedHZValue = selectedProductIDHZValue == productIDHZValue
        return Button {
            selectedProductIDHZValue = productIDHZValue
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(selectedHZValue ? HZTheme.accentHZOrange : .white.opacity(0.3), lineWidth: 1.5)
                        .frame(width: 21, height: 21)
                    if selectedHZValue {
                        Circle().fill(HZTheme.accentHZOrange).frame(width: 11, height: 11)
                    }
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(titleHZValue)
                            .font(.hzHeadline)
                            .foregroundStyle(.white)
                        if let badgeHZValue {
                            Text(badgeHZValue)
                                .font(.hzCaption2.weight(.bold))
                                .foregroundStyle(Color(red: 0.2, green: 0.1, blue: 0.05))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(HZTheme.accentHZOrange)
                                .clipShape(Capsule())
                        }
                    }
                    Text(subtitleHZValue)
                        .font(.hzCaption)
                        .foregroundStyle(.white.opacity(0.6))
                }
                Spacer()
                Text(subscriptionHZValue.displayPriceHZ(for: productIDHZValue))
                    .font(.hzTitle3)
                    .foregroundStyle(.white)
            }
            .padding(15)
            .background(selectedHZValue ? .white.opacity(0.15) : .white.opacity(0.07))
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(selectedHZValue ? HZTheme.accentHZOrange : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }

    private var alreadyPremiumHZ: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 74))
                .foregroundStyle(HZTheme.accentHZGreen)
            Text("高级版已解锁")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("你已拥有全部高级功能，感谢支持。")
                .font(.hzBody)
                .foregroundStyle(.white.opacity(0.72))
            Spacer()
            Button("完成") { dismissHZValue() }
                .buttonStyle(PremiumButtonStyleHZ())
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
    }

    private var purchaseSuccessHZ: some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                Circle().fill(HZTheme.accentHZGreen.opacity(0.2)).frame(width: 140, height: 140)
                Image(systemName: "checkmark")
                    .font(.system(size: 58, weight: .bold))
                    .foregroundStyle(HZTheme.accentHZGreen)
            }
            Text("欢迎加入脉迹高级版")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text("你已解锁全部功能。")
                .font(.hzBody)
                .foregroundStyle(.white.opacity(0.72))
            VStack(alignment: .leading, spacing: 9) {
                ForEach(Array(benefitsHZ.prefix(5).enumerated()), id: \.offset) { pairHZValue in
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(HZTheme.accentHZGreen)
                        Text(pairHZValue.element.1)
                            .font(.hzSubheadline)
                            .foregroundStyle(.white.opacity(0.88))
                        Spacer()
                    }
                }
            }
            .padding(16)
            .background(.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.horizontal, 24)
            Spacer()
            Button("完成") {
                dismissHZValue()
            }
            .buttonStyle(PremiumButtonStyleHZ())
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }

    private var retentionOverlayHZ: some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "gift.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(HZTheme.accentHZOrange)
                Text(retentionLevelHZValue == 1 ? "等等，先别走" : (retentionLevelHZValue == 2 ? "我们真的不想和你告别" : "最后的机会"))
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text(retentionBodyHZ)
                    .font(.hzBody)
                    .foregroundStyle(.white.opacity(0.78))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 6) {
                    Text("周订阅").font(.hzSubheadline).foregroundStyle(.white.opacity(0.7))
                    Text(subscriptionHZValue.displayPriceHZ(for: SubscriptionHZConfig.weeklyProductIDHZ))
                        .font(.hzTitle3)
                        .foregroundStyle(HZTheme.accentHZOrange)
                    Text("/ 周")
                        .font(.hzCaption)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.vertical, 8)
                Button {
                    purchaseHZ(productIDHZValue: SubscriptionHZConfig.weeklyProductIDHZ, isRetentionHZValue: true)
                } label: {
                    Text(retentionButtonTitleHZ)
                }
                .buttonStyle(PremiumButtonStyleHZ())
                .disabled(subscriptionHZValue.isPurchasingHZ)
                .accessibilityIdentifier("retentionOfferButton")
                Button(retentionLevelHZValue >= 3 ? "暂时不需要" : "再看看") {
                    if retentionLevelHZValue >= 3 {
                        dismissHZValue()
                    } else {
                        retentionLevelHZValue += 1
                    }
                }
                .font(.hzSubheadline)
                .foregroundStyle(.white.opacity(0.6))
            }
            .padding(24)
            .frame(maxWidth: 340)
            .background(Color(red: 0.15, green: 0.14, blue: 0.24))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .padding(24)
        }
    }

    private var retentionBodyHZ: String {
        switch retentionLevelHZValue {
        case 1:
            "我们为你的离开准备了一份限时专属优惠。查看一下，也许会有惊喜。"
        case 2:
            "我们相处的时间很愉快，真的不想就此告别。把这份限时优惠带走吧。"
        default:
            "这是为你保留的最后一次专属优惠，机会有限，别错过。"
        }
    }

    private var retentionButtonTitleHZ: String {
        retentionLevelHZValue == 1 ? "领取专属优惠" : (retentionLevelHZValue == 2 ? "获取我的优惠" : "立即领取")
    }

    private func closeTappedHZ() {
        if storeHZValue.isPremiumHZValue || showSuccessHZValue {
            dismissHZValue()
        } else {
            showRetentionHZValue = true
            retentionLevelHZValue = 1
            HZAnalyticsHZ.logRetentionHZ(eventIDHZ: 50201, parametersHZ: ["product_id": SubscriptionHZConfig.weeklyProductIDHZ, "source": "refund_price_retention"])
        }
    }

    private func purchaseHZ(productIDHZValue: String, isRetentionHZValue: Bool) {
        guard !subscriptionHZValue.isPurchasingHZ else { return }
        if isRetentionHZValue {
            HZAnalyticsHZ.logRetentionHZ(eventIDHZ: 50201, parametersHZ: ["product_id": productIDHZValue, "source": "refund_price_retention"])
        }
        Task {
            let outcomeHZValue = await subscriptionHZValue.purchaseHZ(productIDHZValue: productIDHZValue)
            switch outcomeHZValue {
            case .successHZ:
                if isRetentionHZValue {
                    HZAnalyticsHZ.logRetentionHZ(eventIDHZ: 50203, parametersHZ: ["product_id": productIDHZValue, "source": "refund_price_retention"])
                }
                showRetentionHZValue = false
                showSuccessHZValue = true
            case .failedHZ(let reasonHZValue):
                if isRetentionHZValue {
                    HZAnalyticsHZ.logRetentionHZ(eventIDHZ: 50202, parametersHZ: ["product_id": productIDHZValue, "source": "refund_price_retention", "errReason": reasonHZValue])
                }
                messageHZValue = subscriptionHZValue.messageHZ ?? "购买失败，请稍后重试"
            case .cancelledHZ:
                break
            case .pendingHZ:
                messageHZValue = "购买正在等待批准。"
            case .busyHZ:
                break
            }
        }
    }

    private var subscriptionTermsHZ: String {
        """
        订阅条款

        1. 订阅会通过你的 Apple 账户付款，并在当前周期结束后自动续订，除非在结束前至少 24 小时取消。
        2. 你可以在 App Store 账户设置中管理或取消订阅。
        3. 价格由 App Store 显示，可能因地区与税费不同而变化。
        4. 恢复购买时须使用购买时相同的 Apple 账户。
        5. 高级版权益包括无限次心率测量、完整指标解读、全部心理与健康测试、饮食计划、自爱计划与习惯追踪。
        6. 健康测量与测试结果仅供日常参考，不构成医疗诊断。
        """
    }
}

struct PremiumButtonStyleHZ: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.hzHeadline)
            .foregroundStyle(Color(red: 0.18, green: 0.09, blue: 0.05))
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                LinearGradient(colors: [HZTheme.accentHZOrange, Color(red: 1.0, green: 0.80, blue: 0.42)], startPoint: .leading, endPoint: .trailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.99 : 1)
    }
}

enum HZAnalyticsHZ {
    static func logRetentionHZ(eventIDHZ: Int, parametersHZ: [String: String]) {
        #if DEBUG
        print("[RetentionHZ] \(eventIDHZ) \(parametersHZ)")
        #endif
        var eventsHZValue = UserDefaults.standard.array(forKey: "retentionHZEvents") as? [[String: String]] ?? []
        var payloadHZValue = parametersHZ
        payloadHZValue["event_id"] = String(eventIDHZ)
        payloadHZValue["timestamp"] = ISO8601DateFormatter().string(from: Date())
        eventsHZValue.append(payloadHZValue)
        if eventsHZValue.count > 50 { eventsHZValue = Array(eventsHZValue.suffix(50)) }
        UserDefaults.standard.set(eventsHZValue, forKey: "retentionHZEvents")
    }
}
