// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct MeasureTypeHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var paywallHZValue: PaywallHZCoordinator

    @State private var activeModeHZValue: MeasureModeHZ = .fastHZMode
    @State private var showSessionHZValue = false
    @State private var quotaErrorHZValue: String?

    private var remainingHZValue: Int {
        storeHZValue.snapshotHZValue.quotaHZValue.quotaHZRemaining(positionHZValue: PaywallPositionHZ.heartRateHZPosition.quotaIndexHZ)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("测量你的心跳")
                            .font(.hzTitle)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text(storeHZValue.isPremiumHZValue ? "高级版：测量次数不限" : "今日剩余免费测量 \(remainingHZValue) 次")
                            .font(.hzFootnote)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                    Spacer()
                    Button {
                        paywallHZValue.presentHZ(.heartRateHZPosition)
                    } label: {
                        HZBadgeHZ(textHZValue: "高级版", colorHZValue: HZTheme.accentHZOrange, filledHZValue: true)
                    }
                }
                .padding(.top, 8)

                measureTypeCardHZ(modeHZValue: .fastHZMode)
                measureTypeCardHZ(modeHZValue: .accurateHZMode)

                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(HZTheme.accentHZBlue)
                    Text("把食指轻放在后置摄像头上，保持不动。测量过程中屏幕上的心形会随着亮度变为红色。")
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.secondaryHZText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .background(HZTheme.placeholderHZSurface.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 110)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("测量")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                paywallHZValue.presentHZ(.heartRateHZPosition)
            } label: {
                HStack {
                    Image(systemName: "crown.fill")
                    Text(storeHZValue.isPremiumHZValue ? "高级版已解锁" : "获取高级版")
                }
            }
            .buttonStyle(HZPrimaryButtonStyle())
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(HZTheme.pageHZBackground.opacity(0.98).ignoresSafeArea(edges: .bottom))
        }
        .navigationDestination(isPresented: $showSessionHZValue) {
            MeasureSessionHZView(modeHZValue: activeModeHZValue)
        }
        .alert("暂时无法开始", isPresented: Binding(
            get: { quotaErrorHZValue != nil },
            set: { if !$0 { quotaErrorHZValue = nil } }
        )) {
            Button("了解高级版") { paywallHZValue.presentHZ(.heartRateHZPosition) }
            Button("取消", role: .cancel) { quotaErrorHZValue = nil }
        } message: {
            Text(quotaErrorHZValue ?? "")
        }
        .accessibilityIdentifier("measureTypeScreen")
    }

    private func measureTypeCardHZ(modeHZValue: MeasureModeHZ) -> some View {
        Button {
            startMeasurementHZ(modeHZValue: modeHZValue)
        } label: {
            HStack(alignment: .top, spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(modeHZValue == .fastHZMode ? HZTheme.accentHZBlue.opacity(0.15) : HZTheme.heartHZRed.opacity(0.13))
                        .frame(width: 58, height: 58)
                    Image(systemName: modeHZValue == .fastHZMode ? "bolt.heart.fill" : "waveform.path.ecg.rectangle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(modeHZValue == .fastHZMode ? HZTheme.accentHZBlue : HZTheme.heartHZRed)
                }
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Text(modeHZValue.displayHZTitle)
                            .font(.hzTitle3)
                            .foregroundStyle(HZTheme.primaryHZText)
                        if modeHZValue == .accurateHZMode {
                            HZBadgeHZ(textHZValue: "高级版", colorHZValue: HZTheme.accentHZOrange, filledHZValue: true)
                        }
                    }
                    Text(modeHZValue.displayHZSubtitle)
                        .font(.hzSubheadline)
                        .foregroundStyle(HZTheme.secondaryHZText)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 12) {
                        Label("约 25 秒", systemImage: "clock")
                        Label(modeHZValue == .fastHZMode ? "日常记录" : "更严格校验", systemImage: modeHZValue == .fastHZMode ? "checkmark.circle" : "shield.checkered")
                    }
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.tertiaryHZText)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(HZTheme.tertiaryHZText)
                    .padding(.top, 18)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(HZTheme.cardHZBackground)
            .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous)
                    .stroke(HZTheme.accentHZRed.opacity(0.28), lineWidth: modeHZValue == .fastHZMode ? 1.0 : 2.0)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(modeHZValue == .fastHZMode ? "fastMeasureCard" : "accurateMeasureCard")
    }

    private func startMeasurementHZ(modeHZValue: MeasureModeHZ) {
        if modeHZValue == .accurateHZMode && !storeHZValue.isPremiumHZValue {
            paywallHZValue.presentHZ(.heartRateHZPosition)
            return
        }
        if !storeHZValue.isPremiumHZValue {
            guard remainingHZValue > 0 else {
                quotaErrorHZValue = "今日免费测量次数已用完。每天回到应用会自动恢复额度，或升级高级版无限测量。"
                return
            }
            var quotaHZValue = storeHZValue.snapshotHZValue.quotaHZValue
            _ = quotaHZValue.quotaHZConsume(positionHZValue: PaywallPositionHZ.heartRateHZPosition.quotaIndexHZ)
            Task {
                await storeHZValue.applyQuietlyHZ(.updateQuotaHZState(quotaHZValue))
                await MainActor.run {
                    activeModeHZValue = modeHZValue
                    showSessionHZValue = true
                }
            }
        } else {
            activeModeHZValue = modeHZValue
            showSessionHZValue = true
        }
    }
}
