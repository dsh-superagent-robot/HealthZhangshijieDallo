// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct BootstrapHZScreen: View {
    @EnvironmentObject private var storeHZValue: AppHZStore

    var body: some View {
        ZStack {
            HZBackgroundHZ()
            Group {
                if let errorHZValue = storeHZValue.errorHZMessage, !storeHZValue.isReadyHZValue {
                    VStack(spacing: 18) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 42))
                            .foregroundStyle(HZTheme.accentHZOrange)
                        Text("无法读取本地数据")
                            .font(.hzTitle3)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text(errorHZValue)
                            .font(.hzSubheadline)
                            .foregroundStyle(HZTheme.secondaryHZText)
                            .multilineTextAlignment(.center)
                        Button("重试") {
                            Task { await storeHZValue.retryLoadHZ() }
                        }
                        .buttonStyle(HZCompactButtonStyle())
                    }
                    .padding(28)
                } else if !storeHZValue.isReadyHZValue {
                    VStack(spacing: 16) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(HZTheme.heartHZRed)
                        Text("正在准备你的健康数据")
                            .font(.hzBody)
                            .foregroundStyle(HZTheme.secondaryHZText)
                        ProgressView()
                    }
                } else if !storeHZValue.isOnboardingCompletedHZValue {
                    OnboardingHZFlowView()
                        .transition(.opacity)
                } else {
                    PreviewHZWorkspace()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: storeHZValue.isOnboardingCompletedHZValue)
            .animation(.easeInOut(duration: 0.2), value: storeHZValue.isReadyHZValue)

            if let pendingHZValue = storeHZValue.pendingAchievementHZValue {
                AchievementUnlockDialogHZ(achievementHZValue: pendingHZValue)
                    .zIndex(40)
            }

            if let toastHZValue = storeHZValue.toastHZMessage {
                VStack {
                    Spacer()
                    Text(toastHZValue)
                        .font(.hzSubheadline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.black.opacity(0.78))
                        .clipShape(Capsule())
                        .padding(.bottom, 110)
                }
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
                .zIndex(30)
            }
        }
        .task {
            await storeHZValue.loadHZ()
            await storeHZValue.seedDemoDataIfNeededHZ()
            await storeHZValue.resetDailyQuotaIfNeededHZ()
        }
        .onOpenURL { urlHZValue in
            if urlHZValue.scheme == "pulsetrail" {
                NotificationCenter.default.post(name: .habitNotificationHZOpened, object: nil)
            }
        }
    }
}

struct AchievementUnlockDialogHZ: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    let achievementHZValue: AchievementHZRecord

    private var thresholdHZValue: Int {
        AchievementHZEngine.thresholdHZ(for: achievementHZValue.achievementHZID) ?? 0
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 16) {
                AchievementBadgeHZ(thresholdHZValue: thresholdHZValue, sizeHZValue: 92)
                Text("获得新成就")
                    .font(.hzTitle3)
                    .foregroundStyle(HZTheme.primaryHZText)
                Text("累计完成 \(thresholdHZValue) 次测量")
                    .font(.hzSubheadline)
                    .foregroundStyle(HZTheme.secondaryHZText)
                Button("知道了") {
                    storeHZValue.dismissAchievementHZ()
                }
                .buttonStyle(HZPrimaryButtonStyle())
                .padding(.top, 4)
            }
            .padding(24)
            .frame(maxWidth: 320)
            .background(HZTheme.cardHZBackground)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .padding(24)
        }
    }
}
