// Architecture: FunctionalCoreShell
// Layer: Presentation / Application

import Foundation
import SwiftUI

@MainActor
final class AppHZStore: ObservableObject {
    @Published private(set) var snapshotHZValue: RecordsHZSnapshot
    @Published private(set) var isReadyHZValue = false
    @Published private(set) var isBusyHZValue = false
    @Published var errorHZMessage: String?
    @Published var toastHZMessage: String?
    @Published var pendingAchievementHZValue: AchievementHZRecord?
    @Published private(set) var isMeasureFlowActiveHZValue = false

    private let activeHZFeature: any FeatureHZAPI
    private var achievementQueueHZValue: [AchievementHZRecord] = []

    init(featureHZValue: any FeatureHZAPI) {
        self.activeHZFeature = featureHZValue
        self.snapshotHZValue = .emptyHZValue()
    }

    var isOnboardingCompletedHZValue: Bool { snapshotHZValue.onboardingHZValue.onboardingHZCompleted }
    var isPremiumHZValue: Bool { snapshotHZValue.subscriptionHZEntitled }
    var latestMeasurementHZValue: MeasurementHZRecord? { snapshotHZValue.measurementHZActiveRecords.first }
    var profileHZValue: ProfileHZValue { snapshotHZValue.profileHZValue }

    func loadHZ() async {
        guard !isBusyHZValue || !isReadyHZValue else { return }
        isBusyHZValue = true
        defer { isBusyHZValue = false }
        do {
            snapshotHZValue = try await activeHZFeature.loadHZSnapshot()
            errorHZMessage = nil
            isReadyHZValue = true
        } catch {
            errorHZMessage = error.localizedDescription
        }
    }

    func retryLoadHZ() async {
        isReadyHZValue = false
        await loadHZ()
    }

    @discardableResult
    func applyHZ(_ changeHZValue: RecordsHZChange) async throws -> RecordsHZSnapshot {
        let beforeIDsHZValue = snapshotHZValue.achievementHZAcquiredIDs
        do {
            let nextHZValue = try await activeHZFeature.applyHZEdit(changeHZValue)
            snapshotHZValue = nextHZValue
            let newEarnedHZValue = nextHZValue.achievementHZRecords.filter { !beforeIDsHZValue.contains($0.achievementHZID) }
            if !newEarnedHZValue.isEmpty {
                achievementQueueHZValue.append(contentsOf: newEarnedHZValue)
                presentNextAchievementHZ()
            }
            return nextHZValue
        } catch AppHZError.conflictHZValue {
            snapshotHZValue = try await activeHZFeature.loadHZSnapshot()
            errorHZMessage = AppHZError.conflictHZValue.localizedDescription
            throw AppHZError.conflictHZValue
        } catch {
            errorHZMessage = error.localizedDescription
            throw error
        }
    }

    func applyQuietlyHZ(_ changeHZValue: RecordsHZChange) async {
        do {
            _ = try await applyHZ(changeHZValue)
        } catch {
            errorHZMessage = error.localizedDescription
        }
    }

    func presentNextAchievementHZ() {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-HZSuppressAchievementToast") {
            achievementQueueHZValue.removeAll()
            pendingAchievementHZValue = nil
            return
        }
        #endif
        guard pendingAchievementHZValue == nil, !achievementQueueHZValue.isEmpty, !isMeasureFlowActiveHZValue else { return }
        pendingAchievementHZValue = achievementQueueHZValue.removeFirst()
    }

    func setMeasureFlowActiveHZ(_ activeHZValue: Bool) {
        isMeasureFlowActiveHZValue = activeHZValue
        if !activeHZValue {
            presentNextAchievementHZ()
        }
    }

    func dismissAchievementHZ() {
        pendingAchievementHZValue = nil
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            presentNextAchievementHZ()
        }
    }

    func showToastHZ(_ messageHZValue: String) {
        toastHZMessage = messageHZValue
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2.6))
            guard self?.toastHZMessage == messageHZValue else { return }
            withAnimation(.easeOut(duration: 0.2)) { self?.toastHZMessage = nil }
        }
    }

    func completeOnboardingHZ(profileHZValue: ProfileHZValue) async throws {
        var onboardingHZValue = snapshotHZValue.onboardingHZValue
        onboardingHZValue.onboardingHZCompleted = true
        onboardingHZValue.onboardingHZStage = .finishedHZStage
        _ = try await applyHZ(.completeOnboardingHZValue(profileHZValue, onboardingHZValue))
    }

    func advanceOnboardingHZ(to stageHZValue: OnboardingHZStage) async {
        var onboardingHZValue = snapshotHZValue.onboardingHZValue
        onboardingHZValue.onboardingHZStage = stageHZValue
        if stageHZValue != .welcomeHZStage {
            onboardingHZValue.onboardingHZProfileIntroSeen = true
        }
        await applyQuietlyHZ(.updateOnboardingHZValue(onboardingHZValue))
    }

    func resetDailyQuotaIfNeededHZ() async {
        let quotaHZValue = snapshotHZValue.quotaHZValue
        let todayHZValue = Calendar.current.startOfDay(for: Date())
        if let lastDateHZValue = quotaHZValue.quotaHZLastResetDate,
           Calendar.current.isDate(lastDateHZValue, inSameDayAs: todayHZValue) {
            return
        }
        var nextQuotaHZValue = quotaHZValue
        nextQuotaHZValue.quotaHZResetCurrent()
        await applyQuietlyHZ(.updateQuotaHZState(nextQuotaHZValue))
    }

    func clearAllDataHZ() async throws {
        _ = try await applyHZ(.clearAllHZData)
        achievementQueueHZValue.removeAll()
        pendingAchievementHZValue = nil
    }

    func refreshSnapshotHZ() async {
        do {
            snapshotHZValue = try await activeHZFeature.loadHZSnapshot()
        } catch {
            errorHZMessage = error.localizedDescription
        }
    }

    func replaceSubscriptionHZ(_ stateHZValue: SubscriptionHZState) async {
        await applyQuietlyHZ(.updateSubscriptionHZState(stateHZValue))
    }

    func seedDemoDataIfNeededHZ() async {
        #if DEBUG
        guard ProcessInfo.processInfo.arguments.contains("-HZSeedDemo") else { return }
        guard snapshotHZValue.measurementHZRecords.isEmpty else { return }
        var profileHZValue = snapshotHZValue.profileHZValue
        profileHZValue.profileHZSex = .femaleHZValue
        profileHZValue.profileHZBirthDate = Calendar.current.date(byAdding: .year, value: -32, to: Date())
        profileHZValue.profileHZHeightCm = 166
        profileHZValue.profileHZWeightKg = 56
        profileHZValue.profileHUsesMetric = true
        profileHZValue.profileHZHealthKitRequested = false
        var onboardingHZValue = snapshotHZValue.onboardingHZValue
        onboardingHZValue.onboardingHZCompleted = true
        onboardingHZValue.onboardingHZStage = .finishedHZStage
        try? await applyHZ(.completeOnboardingHZValue(profileHZValue, onboardingHZValue))
        let nowHZValue = Date()
        for indexHZValue in 0..<9 {
            let dateHZValue = Calendar.current.date(byAdding: .day, value: -indexHZValue, to: nowHZValue) ?? nowHZValue
            let pulseHZValue = 62.0 + Double((indexHZValue * 5) % 17)
            let hrvHZValue = 48.0 + Double((indexHZValue * 7) % 22)
            let measurementHZValue = MeasurementHZRecord(
                measurementHZID: UUID(), measurementHZDate: dateHZValue, measurementHZMode: .fastHZMode,
                measurementHZPulse: pulseHZValue, measurementHZHRV: hrvHZValue, measurementHRMSSD: hrvHZValue * 1.1,
                measurementHSDNN: hrvHZValue * 1.4, measurementHCOV: 6.2, measurementHPNN50: 18.5,
                measurementHLF: 34, measurementHHF: 46, measurementHVLF: 20,
                measurementHStressIndex: 42, measurementHStressLevel: 42, measurementHRespiratoryRate: 14,
                measurementHEnergy: 72, measurementHHeartScore: 81, measurementHMood: indexHZValue % 5,
                measurementHTagIDs: indexHZValue % 2 == 0 ? ["resting"] : ["afterSleep"],
                measurementHNote: "", measurementHSystolic: 118, measurementHDiastolic: 76,
                measurementHOxygen: 98, measurementHZSoftDeleted: false, measurementHZHealthKitSynced: false
            )
            try? await applyHZ(.addMeasurementHZRecord(measurementHZValue))
        }
        let calendarHZValue = Calendar.current
        var remindersHZValue: [HabitReminderHZValue] = [
            HabitReminderHZValue(reminderHZID: UUID(), reminderHZHour: 8, reminderHZMinute: 0, reminderHZEnabled: true)
        ]
        let habitHZValue = HabitHZRecord(
            habitHZID: UUID(), habitHZName: "喝水", habitHZCreatedDate: nowHZValue,
            habitHZStartDate: calendarHZValue.date(byAdding: .day, value: -6, to: nowHZValue) ?? nowHZValue,
            habitHZColor: .blueHZColor, habitHZSymbol: "drop.fill",
            habitHZReminders: remindersHZValue, habitHZRepeat: .defaultHZValue(),
            habitHZNotificationRequestID: "demo-habit"
        )
        try? await applyHZ(.saveHabitHZRecord(habitHZValue))
        for offsetHZValue in 0..<6 {
            let logDateHZValue = calendarHZValue.date(byAdding: .day, value: -offsetHZValue, to: nowHZValue) ?? nowHZValue
            let logHZValue = HabitLogHZRecord(
                habitLogHZID: UUID(), habitLogHZHabitID: habitHZValue.habitHZID,
                habitLogHZDate: logDateHZValue, habitLogHZCompleted: true
            )
            try? await applyHZ(.setHabitLogHZRecord(logHZValue))
        }
        remindersHZValue.removeAll()
        if ProcessInfo.processInfo.arguments.contains("-HZPremiumPreview") {
            var subscriptionHZValue = snapshotHZValue.subscriptionHZValue
            subscriptionHZValue.subscriptionHZActive = true
            subscriptionHZValue.subscriptionHZProductID = SubscriptionHZConfig.productIDsHZ.last
            subscriptionHZValue.subscriptionHZExpirationDate = calendarHZValue.date(byAdding: .year, value: 1, to: nowHZValue)
            subscriptionHZValue.subscriptionHZAutoRenews = true
            subscriptionHZValue.subscriptionHZPurchaseType = "subscription"
            subscriptionHZValue.subscriptionHZGraceDays = 3
            subscriptionHZValue.subscriptionHZTrial = false
            subscriptionHZValue.subscriptionHZPriceCents = 3999
            subscriptionHZValue.subscriptionHZCurrencyCode = "CNY"
            try? await applyHZ(.updateSubscriptionHZState(subscriptionHZValue))
        }
        #endif
    }
}

enum SubscriptionHZConfig {
    static let productIDsHZ = [
        "com.hearts.healthy.spark.week.sj",
        "com.hearts.healthy.spark.year.sj"
    ]
    static let weeklyProductIDHZ = "com.hearts.healthy.spark.week.sj"
    static let yearlyProductIDHZ = "com.hearts.healthy.spark.year.sj"
    static let fallbackPriceCentsHZ: [String: Int] = [
        weeklyProductIDHZ: 799,
        yearlyProductIDHZ: 3999
    ]
    static let privacyURLHZ = URL(string: "https://annuobiz.com/maiji/privacy.html")!
    static let supportEmailHZ = ""
    static let appNameHZHans = "脉迹"
}
