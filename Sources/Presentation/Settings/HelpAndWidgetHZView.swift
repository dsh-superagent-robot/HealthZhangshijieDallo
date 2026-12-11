// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct HealthAccessGuideHZView: View {
    @Environment(\.dismiss) private var dismissHZValue

    private let stepsHZ: [(String, String)] = [
        ("1. 打开健康 App", "在 iPhone 上打开系统“健康”应用。"),
        ("2. 前往共享", "点击右下角“共享”标签。"),
        ("3. 前往 App > 脉迹", "在 App 列表中找到“脉迹”。"),
        ("4. 全部开启", "打开所有需要同步的分类开关。")
    ]

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("授予健康 App 访问权限")
                    .font(.hzTitle2)
                    .foregroundStyle(HZTheme.primaryHZText)
                Spacer()
                Button {
                    dismissHZValue()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(HZTheme.secondaryHZText)
                        .frame(width: 30, height: 30)
                        .background(HZTheme.placeholderHZSurface)
                        .clipShape(Circle())
                }
            }
            .padding(.top, 22)
            VStack(spacing: 10) {
                ForEach(Array(stepsHZ.enumerated()), id: \.offset) { pairHZValue in
                    HStack(spacing: 12) {
                        Image(systemName: ["heart.fill", "square.and.arrow.up", "app.badge.fill", "checkmark.circle.fill"][min(pairHZValue.offset, 3)])
                            .font(.system(size: 20))
                            .foregroundStyle(HZTheme.accentHZRed)
                            .frame(width: 32)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(pairHZValue.element.0)
                                .font(.hzSubheadline.weight(.semibold))
                                .foregroundStyle(HZTheme.primaryHZText)
                            Text(pairHZValue.element.1)
                                .font(.hzFootnote)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                        Spacer()
                    }
                    .padding(12)
                    .background(HZTheme.popupHZCell)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                }
            }
            Button("好") { dismissHZValue() }
                .buttonStyle(HZPrimaryButtonStyle())
            Text("如果已授权但仍无法同步，请到“设置” > “隐私与安全性” > “健康”中检查权限。")
                .font(.hzCaption)
                .foregroundStyle(HZTheme.secondaryHZText)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.horizontal, 20)
        .background(HZTheme.popupHZBackground.ignoresSafeArea())
        .accessibilityIdentifier("healthGuideScreen")
    }
}

struct WidgetGuideHZView: View {
    @Environment(\.dismiss) private var dismissHZValue
    @State private var pageHZValue = 0

    private let stepsHZ: [(String, String, String)] = [
        ("长按主屏幕", "长按主屏幕任意位置，直到应用开始抖动。", "hand.tap.fill"),
        ("点击添加按钮", "点击左上角的“+”按钮。", "plus.circle.fill"),
        ("选择脉迹", "在小组件预览中选择“脉迹”，或向下滚动应用列表找到它。", "heart.circle.fill"),
        ("选择尺寸", "左右滑动选择小组件尺寸，然后点击“添加小组件”。", "rectangle.3.group.fill"),
        ("放置并完成", "把小组件放到主屏幕，然后点击右上角“完成”。", "checkmark.circle.fill")
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("如何把小组件添加到主屏幕")
                    .font(.hzTitle3)
                    .foregroundStyle(HZTheme.primaryHZText)
                Spacer()
                Button {
                    dismissHZValue()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(HZTheme.secondaryHZText)
                        .frame(width: 30, height: 30)
                        .background(HZTheme.placeholderHZSurface)
                        .clipShape(Circle())
                }
                .accessibilityIdentifier("closeWidgetGuide")
                .accessibilityLabel("关闭")
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 12)
            TabView(selection: $pageHZValue) {
                ForEach(Array(stepsHZ.enumerated()), id: \.offset) { pairHZValue in
                    VStack(spacing: 16) {
                        Spacer()
                        ZStack {
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [HZTheme.accentHZBlue.opacity(0.25), HZTheme.heartHZRed.opacity(0.18)],
                                        startPoint: .topLeading, endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 190, height: 190)
                            Image(systemName: pairHZValue.element.2)
                                .font(.system(size: 66, weight: .light))
                                .foregroundStyle(HZTheme.heartHZRed)
                        }
                        Text(pairHZValue.element.0)
                            .font(.hzTitle2)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text(pairHZValue.element.1)
                            .font(.hzBody)
                            .foregroundStyle(HZTheme.secondaryHZText)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 26)
                        Spacer()
                    }
                    .tag(pairHZValue.offset)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            VStack(spacing: 10) {
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: 1)
                    .overlay(
                        Rectangle()
                            .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                            .foregroundStyle(HZTheme.dashedHZLine)
                    )
                    .padding(.horizontal, 22)
                HStack(spacing: 6) {
                    ForEach(0..<stepsHZ.count, id: \.self) { indexHZValue in
                        Capsule()
                            .fill(indexHZValue <= pageHZValue ? HZTheme.heartHZRed : HZTheme.ringHZTrack)
                            .frame(height: 4)
                            .animation(.easeInOut(duration: 0.4), value: pageHZValue)
                    }
                }
                .padding(.horizontal, 22)
                Text("第 \(pageHZValue + 1) / \(stepsHZ.count) 步")
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .padding(.bottom, 18)
            }
        }
        .background(HZTheme.widgetHZBackground.ignoresSafeArea())
        .accessibilityIdentifier("widgetGuideScreen")
    }
}

struct AboutHZView: View {
    @Environment(\.dismiss) private var dismissHZValue
    @EnvironmentObject private var storeHZValue: AppHZStore

    private var versionHZValue: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
    }
    private var buildHZValue: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(LinearGradient(colors: [HZTheme.heartHZRed, HZTheme.accentHZBlue], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 96, height: 96)
                    Image(systemName: "heart.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.white)
                }
                Text("脉迹")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(HZTheme.primaryHZText)
                Text("版本 \(versionHZValue) · 构建 \(buildHZValue)")
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.secondaryHZText)
                Text("用手指和相机，听见心跳背后的健康信号。")
                    .font(.hzBody)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .multilineTextAlignment(.center)
                VStack(spacing: 0) {
                    aboutRowHZ(titleHZValue: "隐私政策", valueHZValue: "annuobiz.com") {
                        if let urlHZValue = URL(string: SubscriptionHZConfig.privacyURLHZ.absoluteString) {
                            UIApplication.shared.open(urlHZValue)
                        }
                    }
                    aboutRowHZ(titleHZValue: "支持", valueHZValue: "App Store 产品页") {
                        UIApplication.shared.open(URL(string: "https://apps.apple.com/")!)
                    }
                }
                .background(HZTheme.cardHZBackground)
                .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
                Text("本应用提供的测量结果与内容仅供日常健康参考，不构成医疗诊断或治疗建议。")
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.tertiaryHZText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 18)
            }
            .padding(20)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("关于脉迹")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("关闭") { dismissHZValue() }
            }
        }
    }

    private func aboutRowHZ(titleHZValue: String, valueHZValue: String, actionHZValue: @escaping () -> Void) -> some View {
        Button(action: actionHZValue) {
            HStack {
                Text(titleHZValue).font(.hzBody).foregroundStyle(HZTheme.primaryHZText)
                Spacer()
                Text(valueHZValue).font(.hzCaption).foregroundStyle(HZTheme.secondaryHZText)
                Image(systemName: "arrow.up.right").font(.system(size: 11)).foregroundStyle(HZTheme.tertiaryHZText)
            }
            .padding(14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct FAQHZView: View {
    @Environment(\.dismiss) private var dismissHZValue
    @State private var expandedIndexHZValue: Int?

    private let itemsHZ: [(String, String)] = [
        ("测量时手指应该怎么放？", "把食指指腹轻轻覆盖后置摄像头与闪光灯，不要用力按压。屏幕上的心形变为红色后保持不动 25 秒。"),
        ("为什么测量没有结果？", "手指移动、覆盖不全、环境过暗或手部过冷都会影响信号。请重新测量，必要时把手搓热。"),
        ("测量结果能作为医疗依据吗？", "不能。脉迹使用接触式 PPG 估算指标，结果仅供日常健康参考，不构成诊断或治疗建议。"),
        ("为什么能量和心脏评分显示“更多数据”？", "这两项需要完整的性别、年龄、身高和体重资料，补全资料后即可计算。"),
        ("如何取消订阅？", "订阅由 App Store 管理。请在系统“设置” > Apple 账户 > “订阅”中管理或取消。"),
        ("如何恢复购买？", "在“设置” > “恢复购买”中操作。请使用购买时相同的 Apple 账户。"),
        ("如何删除我的数据？", "在“设置” > “清除本地数据”中删除本机保存的记录。健康 App 中已写入的数据需要在健康 App 内删除。"),
        ("健康数据同步是如何工作的？", "脉迹只在你授权并主动刷新时读取健康数据，没有后台观察者；测量完成后会写入心率。")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(Array(itemsHZ.enumerated()), id: \.offset) { pairHZValue in
                    VStack(alignment: .leading, spacing: 6) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                expandedIndexHZValue = expandedIndexHZValue == pairHZValue.offset ? nil : pairHZValue.offset
                            }
                        } label: {
                            HStack {
                                Text(pairHZValue.element.0)
                                    .font(.hzHeadline)
                                    .foregroundStyle(HZTheme.primaryHZText)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(HZTheme.tertiaryHZText)
                                    .rotationEffect(.degrees(expandedIndexHZValue == pairHZValue.offset ? 180 : 0))
                            }
                        }
                        .buttonStyle(.plain)
                        if expandedIndexHZValue == pairHZValue.offset {
                            Text(pairHZValue.element.1)
                                .font(.hzSubheadline)
                                .foregroundStyle(HZTheme.secondaryHZText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(14)
                    .background(HZTheme.cardHZBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .padding(18)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("常见问题")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("关闭") { dismissHZValue() }
            }
        }
    }
}

struct SupportHZView: View {
    @Environment(\.dismiss) private var dismissHZValue

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("需要帮助？")
                    .font(.hzTitle2)
                    .foregroundStyle(HZTheme.primaryHZText)
                Text("如果你遇到数据、订阅或测量方面的问题，可以通过 App Store 产品页面的支持渠道联系我们，或查看常见问题。")
                    .font(.hzBody)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .fixedSize(horizontal: false, vertical: true)
                Text("支持邮箱：App Store 产品页面")
                    .font(.hzSubheadline)
                    .foregroundStyle(HZTheme.primaryHZText)
                Text("为保护隐私，请不要在公开渠道发送包含健康数据的截图。")
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.tertiaryHZText)
            }
            .padding(20)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("支持")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("关闭") { dismissHZValue() }
            }
        }
    }
}

struct PrivacyTextHZView: View {
    @Environment(\.dismiss) private var dismissHZValue

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("我们如何保护你的数据")
                    .font(.hzTitle2)
                    .foregroundStyle(HZTheme.primaryHZText)
                privacyParagraphHZ("相机画面只在本机处理。指尖的亮度信号用于估算脉搏，不会保存或上传视频与照片。")
                privacyParagraphHZ("个人资料、测量记录、习惯、自爱计划与测评结果默认保存在本机应用沙盒内。你可以随时在设置中清除。")
                privacyParagraphHZ("健康数据只在你授权后读取，并在测量完成后写入心率。没有后台观察者或后台投递。")
                privacyParagraphHZ("订阅由 App Store 处理。我们不会获取你的支付卡信息。")
                Link("查看完整隐私政策", destination: SubscriptionHZConfig.privacyURLHZ)
                    .font(.hzSubheadline.weight(.semibold))
                    .foregroundStyle(HZTheme.accentHZBlue)
                Text("正式上线前，隐私政策与服务条款须由项目方审核并补充主体信息与联系方式。")
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.tertiaryHZText)
            }
            .padding(20)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("隐私保护说明")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("关闭") { dismissHZValue() }
            }
        }
    }

    private func privacyParagraphHZ(_ textHZValue: String) -> some View {
        Text(textHZValue)
            .font(.hzBody)
            .foregroundStyle(HZTheme.secondaryHZText)
            .fixedSize(horizontal: false, vertical: true)
    }
}
