// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct AchievementsHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue

    private var sortedAchievementIDsHZValue: [String] {
        AchievementHZEngine.thresholdsHZ.map(AchievementHZEngine.identifierHZ(for:))
    }

    private var acquiredIDsHZValue: Set<String> { storeHZValue.snapshotHZValue.achievementHZAcquiredIDs }
    private var totalCountHZValue: Int { storeHZValue.snapshotHZValue.measurementHZTotalCount }
    private var streakHZValue: Int { AchievementHZEngine.streakHZ(measurementDatesHZ: storeHZValue.snapshotHZValue.measurementHZActiveRecords.map(\.measurementHZDate)) }
    private var longestStreakHZValue: Int { AchievementHZEngine.longestStreakHZ(measurementDatesHZ: storeHZValue.snapshotHZValue.measurementHZActiveRecords.map(\.measurementHZDate)) }
    private var nextThresholdHZValue: Int? { AchievementHZEngine.nextAchievementHZ(totalHZCount: totalCountHZValue) }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                progressCardHZ
                if acquiredIDsHZValue.isEmpty {
                    HZCardHZ {
                        HZEmptyStateHZ(
                            symbolHZValue: "rosette",
                            titleHZValue: "还没有成就",
                            messageHZValue: "完成第一次心率测量，领取你的第一枚成就徽章。"
                        )
                    }
                }
                achievementSectionHZ(titleHZValue: "已获得", showAcquiredHZValue: true)
                achievementSectionHZ(titleHZValue: "未获得", showAcquiredHZValue: false)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 30)
            .padding(.top, 8)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("你的成就")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("关闭") { dismissHZValue() }
                    .foregroundStyle(HZTheme.accentHZRed)
            }
        }
        .accessibilityIdentifier("achievementsScreen")
    }

    private var progressCardHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    if let nextThresholdHZValue {
                        AchievementBadgeHZ(thresholdHZValue: nextThresholdHZValue, sizeHZValue: 74, lockedHZValue: true)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("下一个成就")
                            .font(.hzCaption)
                            .foregroundStyle(HZTheme.secondaryHZText)
                        if let nextThresholdHZValue {
                            Text("完成 \(nextThresholdHZValue) 次测量")
                                .font(.hzTitle3)
                                .foregroundStyle(HZTheme.primaryHZText)
                        } else {
                            Text("你已完成全部成就")
                                .font(.hzTitle3)
                                .foregroundStyle(HZTheme.primaryHZText)
                        }
                        Text("已累计 \(totalCountHZValue) 次测量")
                            .font(.hzFootnote)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                    Spacer()
                }
                GeometryReader { proxyHZValue in
                    ZStack(alignment: .leading) {
                        Capsule().fill(HZTheme.ringHZTrack.opacity(0.3))
                        Capsule()
                            .fill(LinearGradient(colors: [HZTheme.accentHZBlue, HZTheme.heartHZRed], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(10, proxyHZValue.size.width * progressFractionHZ))
                    }
                }
                .frame(height: 10)
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("连续测量")
                            .font(.hzCaption)
                            .foregroundStyle(HZTheme.secondaryHZText)
                        Text("连续 \(streakHZValue) 天")
                            .font(.hzBody.weight(.semibold))
                            .foregroundStyle(HZTheme.primaryHZText)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("最长连续")
                            .font(.hzCaption)
                            .foregroundStyle(HZTheme.secondaryHZText)
                        Text("\(longestStreakHZValue) 天")
                            .font(.hzBody.weight(.semibold))
                            .foregroundStyle(HZTheme.primaryHZText)
                    }
                }
                if nextThresholdHZValue == nil {
                    Text("你已完成全部成就。")
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.accentHZGreen)
                }
            }
        }
    }

    private var progressFractionHZ: Double {
        guard let nextThresholdHZValue, nextThresholdHZValue > 0 else { return 1 }
        let previousHZValue = AchievementHZEngine.thresholdsHZ.last(where: { $0 <= totalCountHZValue }) ?? 0
        let spanHZValue = max(nextThresholdHZValue - previousHZValue, 1)
        return min(max(Double(totalCountHZValue - previousHZValue) / Double(spanHZValue), 0), 1)
    }

    @ViewBuilder
    private func achievementSectionHZ(titleHZValue: String, showAcquiredHZValue: Bool) -> some View {
        let thresholdsHZValue = AchievementHZEngine.thresholdsHZ.filter { thresholdHZValue in
            acquiredIDsHZValue.contains(AchievementHZEngine.identifierHZ(for: thresholdHZValue)) == showAcquiredHZValue
        }
        if !thresholdsHZValue.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(titleHZValue)
                    .font(.hzTitle3)
                    .foregroundStyle(HZTheme.primaryHZText)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 12)], spacing: 12) {
                    ForEach(thresholdsHZValue, id: \.self) { thresholdHZValue in
                        VStack(spacing: 6) {
                            AchievementBadgeHZ(thresholdHZValue: thresholdHZValue, sizeHZValue: 76, lockedHZValue: !showAcquiredHZValue)
                            Text("\(thresholdHZValue) 次")
                                .font(.hzFootnote.weight(.semibold))
                                .foregroundStyle(HZTheme.primaryHZText)
                            Text("\(AchievementHZEngine.groupHZ(for: thresholdHZValue)) · \(AchievementHZEngine.levelHZ(for: thresholdHZValue))")
                                .font(.hzCaption2)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(HZTheme.cardHZBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .opacity(showAcquiredHZValue ? 1 : 0.62)
                    }
                }
            }
        }
    }
}

struct AchievementBadgeHZ: View {
    let thresholdHZValue: Int
    var sizeHZValue: CGFloat = 90
    var lockedHZValue: Bool = false

    private var groupColorHZValue: Color {
        switch AchievementHZEngine.groupHZ(for: thresholdHZValue) {
        case "青铜": Color(red: 0.78, green: 0.55, blue: 0.36)
        case "白银": Color(red: 0.66, green: 0.72, blue: 0.78)
        case "黄金": Color(red: 0.93, green: 0.73, blue: 0.32)
        default: Color(red: 0.68, green: 0.56, blue: 0.86)
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(colors: [groupColorHZValue.opacity(0.95), groupColorHZValue.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .frame(width: sizeHZValue, height: sizeHZValue)
            Circle()
                .stroke(Color.white.opacity(0.85), lineWidth: 4)
                .frame(width: sizeHZValue - 8, height: sizeHZValue - 8)
            VStack(spacing: 1) {
                Image(systemName: lockedHZValue ? "lock.fill" : "heart.fill")
                    .font(.system(size: sizeHZValue * 0.26, weight: .semibold))
                Text("\(thresholdHZValue)")
                    .font(.system(size: sizeHZValue * 0.24, weight: .bold, design: .rounded))
            }
            .foregroundStyle(.white)
        }
        .frame(width: sizeHZValue, height: sizeHZValue)
        .grayscale(lockedHZValue ? 0.55 : 0)
        .accessibilityLabel("\(thresholdHZValue) 次测量成就")
    }
}
