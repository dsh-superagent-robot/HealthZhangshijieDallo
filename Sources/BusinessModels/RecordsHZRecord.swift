// Architecture: FunctionalCoreShell
// Layer: Domain

import Foundation

enum SexHZValue: Int, Codable, CaseIterable, Sendable {
    case otherHZValue = 0
    case femaleHZValue = 1
    case unsetHZValue = 3
    case maleHZValue = 32

    var displayHZName: String {
        switch self {
        case .maleHZValue: "男"
        case .femaleHZValue: "女"
        case .otherHZValue: "其它"
        case .unsetHZValue: "未设置"
        }
    }

    var gradingHZIsMale: Bool { self == .maleHZValue }
}

struct ProfileHZValue: Codable, Equatable, Sendable {
    var profileHZSex: SexHZValue
    var profileHZBirthDate: Date?
    var profileHZHeightCm: Double?
    var profileHZWeightKg: Double?
    var profileHUsesMetric: Bool
    var profileHZHealthKitRequested: Bool

    static func defaultHZValue() -> ProfileHZValue {
        ProfileHZValue(
            profileHZSex: .unsetHZValue,
            profileHZBirthDate: nil,
            profileHZHeightCm: nil,
            profileHZWeightKg: nil,
            profileHUsesMetric: Locale.current.measurementSystem != .us,
            profileHZHealthKitRequested: false
        )
    }

    var profileHZAge: Int? {
        guard let profileHZBirthDate else { return nil }
        let profileHZComponents = Calendar.current.dateComponents([.year], from: profileHZBirthDate, to: Date())
        guard let profileHZYears = profileHZComponents.year, profileHZYears >= 0, profileHZYears <= 150 else { return nil }
        return profileHZYears
    }

    var profileHZIsComplete: Bool {
        profileHZSex != .unsetHZValue && profileHZAge != nil && profileHZHeightCm != nil && profileHZWeightKg != nil
    }
}

enum OnboardingHZStage: String, Codable, Sendable {
    case welcomeHZStage
    case profileHZStage
    case notificationHZStage
    case finishedHZStage
}

struct OnboardingHZState: Codable, Equatable, Sendable {
    var onboardingHZCompleted: Bool
    var onboardingHZStage: OnboardingHZStage
    var onboardingHZProfileIntroSeen: Bool

    static func defaultHZValue() -> OnboardingHZState {
        OnboardingHZState(onboardingHZCompleted: false, onboardingHZStage: .welcomeHZStage, onboardingHZProfileIntroSeen: false)
    }
}

enum MeasureModeHZ: String, Codable, CaseIterable, Sendable {
    case fastHZMode = "fast"
    case accurateHZMode = "accurate"

    var displayHZTitle: String { self == .fastHZMode ? "快速测量" : "精确测量" }
    var displayHZSubtitle: String {
        self == .fastHZMode ? "约 25 秒，适合日常快速记录" : "约 25 秒，更严格的信号质量校验"
    }
}

struct MeasurementHZRecord: Codable, Equatable, Identifiable, Sendable {
    let measurementHZID: UUID
    var measurementHZDate: Date
    var measurementHZMode: MeasureModeHZ
    var measurementHZPulse: Double
    var measurementHZHRV: Double
    var measurementHRMSSD: Double
    var measurementHSDNN: Double
    var measurementHCOV: Double
    var measurementHPNN50: Double
    var measurementHLF: Double
    var measurementHHF: Double
    var measurementHVLF: Double
    var measurementHStressIndex: Double
    var measurementHStressLevel: Double
    var measurementHRespiratoryRate: Double
    var measurementHEnergy: Double
    var measurementHHeartScore: Double
    var measurementHMood: Int?
    var measurementHTagIDs: [String]
    var measurementHNote: String
    var measurementHSystolic: Double?
    var measurementHDiastolic: Double?
    var measurementHOxygen: Double?
    var measurementHZSoftDeleted: Bool
    var measurementHZHealthKitSynced: Bool

    var id: UUID { measurementHZID }

    var measurementHIsValid: Bool {
        measurementHZPulse >= 40 && measurementHZPulse <= 240 && !measurementHZSoftDeleted
    }
}

struct ActivityTagHZRecord: Codable, Equatable, Identifiable, Sendable {
    let activityHZID: String
    var activityHZName: String
    var activityHEmoji: String
    var activityHOrder: Int

    var id: String { activityHZID }
}

struct AchievementHZRecord: Codable, Equatable, Identifiable, Sendable {
    let achievementHZID: String
    var achievementHZEarnedDate: Date

    var id: String { achievementHZID }
}

struct HabitReminderHZValue: Codable, Equatable, Identifiable, Sendable {
    let reminderHZID: UUID
    var reminderHZHour: Int
    var reminderHZMinute: Int
    var reminderHZEnabled: Bool

    var id: UUID { reminderHZID }
}

struct HabitRepeatHZValue: Codable, Equatable, Sendable {
    var repeatHZWeekly: Bool
    var repeatHZWeekdays: [Bool]

    static func defaultHZValue() -> HabitRepeatHZValue {
        HabitRepeatHZValue(repeatHZWeekly: true, repeatHZWeekdays: [true, true, true, true, true, false, false])
    }
}

enum HabitColorHZ: String, Codable, CaseIterable, Sendable {
    case blueHZColor, orangeHZColor, greenHZColor, redHZColor, pinkHZColor

    var displayHZName: String {
        switch self {
        case .blueHZColor: "蓝色"
        case .orangeHZColor: "橙色"
        case .greenHZColor: "绿色"
        case .redHZColor: "红色"
        case .pinkHZColor: "粉色"
        }
    }
}

struct HabitHZRecord: Codable, Equatable, Identifiable, Sendable {
    let habitHZID: UUID
    var habitHZName: String
    var habitHZCreatedDate: Date
    var habitHZStartDate: Date
    var habitHZColor: HabitColorHZ
    var habitHZSymbol: String
    var habitHZReminders: [HabitReminderHZValue]
    var habitHZRepeat: HabitRepeatHZValue
    var habitHZNotificationRequestID: String

    var id: UUID { habitHZID }
}

struct HabitLogHZRecord: Codable, Equatable, Identifiable, Sendable {
    let habitLogHZID: UUID
    let habitLogHZHabitID: UUID
    var habitLogHZDate: Date
    var habitLogHZCompleted: Bool

    var id: UUID { habitLogHZID }
}

struct LoveChallengeHZRecord: Codable, Equatable, Identifiable, Sendable {
    let loveChallengeHZID: UUID
    var loveChallengeHZTitle: String
    var loveChallengeHZDay: Int
    var loveChallengeHZCompleted: Bool

    var id: UUID { loveChallengeHZID }
}

struct LoveProgramHZRecord: Codable, Equatable, Identifiable, Sendable {
    let loveProgramHZID: UUID
    var loveProgramHZStartDate: Date
    var loveProgramHZEndDate: Date
    var loveProgramHZActiveDays: Int
    var loveProgramHZShowsReadyPage: Bool
    var loveProgramHZChallenges: [LoveChallengeHZRecord]

    var id: UUID { loveProgramHZID }
}

struct LoveAnswersHZRecord: Codable, Equatable, Sendable {
    var loveAnswerHZAchieve: String
    var loveAnswerHZNiceThing: String
    var loveAnswerHZLastPraise: String
    var loveAnswerHZImportance: String
    var loveAnswerHZGoodAt: String
    var loveAnswerHZMotivation: String
    var loveAnswerHZImprove: String
    var loveAnswerHZTypicalDay: String

    static func defaultHZValue() -> LoveAnswersHZRecord {
        LoveAnswersHZRecord(
            loveAnswerHZAchieve: "", loveAnswerHZNiceThing: "", loveAnswerHZLastPraise: "",
            loveAnswerHZImportance: "", loveAnswerHZGoodAt: "", loveAnswerHZMotivation: "",
            loveAnswerHZImprove: "", loveAnswerHZTypicalDay: ""
        )
    }
}

enum AssessmentHZKind: String, Codable, Sendable {
    case questionnaireHZKind
    case heartRiskHZKind
    case heartHealthHZKind
    case mentalHealthHZKind
}

struct AssessmentResultHZRecord: Codable, Equatable, Identifiable, Sendable {
    let assessmentHZID: UUID
    var assessmentHZKind: AssessmentHZKind
    var assessmentHZReferenceID: Int
    var assessmentHZTitle: String
    var assessmentHZDate: Date
    var assessmentHZScore: Int
    var assessmentHZSecondaryScore: Int
    var assessmentHZLevelTitle: String
    var assessmentHZLevelDetail: String
    var assessmentHZProgressVisible: Bool

    var id: UUID { assessmentHZID }
}

struct SubscriptionHZState: Codable, Equatable, Sendable {
    var subscriptionHZActive: Bool
    var subscriptionHZProductID: String?
    var subscriptionHZExpirationDate: Date?
    var subscriptionHZAutoRenews: Bool
    var subscriptionHZPurchaseType: String
    var subscriptionHZGraceDays: Int
    var subscriptionHZTrial: Bool
    var subscriptionHZPriceCents: Int?
    var subscriptionHZCurrencyCode: String?
    var subscriptionHZSealedPayload: Data?
    var subscriptionHZRetentionLevel: Int

    static func defaultHZValue() -> SubscriptionHZState {
        SubscriptionHZState(
            subscriptionHZActive: false, subscriptionHZProductID: nil, subscriptionHZExpirationDate: nil,
            subscriptionHZAutoRenews: false, subscriptionHZPurchaseType: "", subscriptionHZGraceDays: 0,
            subscriptionHZTrial: false, subscriptionHZPriceCents: nil, subscriptionHZCurrencyCode: nil,
            subscriptionHZSealedPayload: nil, subscriptionHZRetentionLevel: 0
        )
    }

    func subscriptionHZEntitled(nowHZValue: Date) -> Bool {
        guard subscriptionHZActive else { return false }
        guard let expiration = subscriptionHZExpirationDate else { return true }
        return expiration.addingTimeInterval(TimeInterval(max(subscriptionHZGraceDays, 0) * 86_400)) > nowHZValue
    }
}

struct QuotaHZState: Codable, Equatable, Sendable {
    var quotaHZDefaultVector: String
    var quotaHZCurrentVector: String
    var quotaHZLastResetDate: Date?

    static let quotaHZDefaults = [3, 1, 1, 1, 1, 1, 1, 1, 1, 1]

    static func defaultHZValue() -> QuotaHZState {
        let vector = quotaHZDefaults.map(String.init).joined(separator: ",")
        return QuotaHZState(quotaHZDefaultVector: vector, quotaHZCurrentVector: vector, quotaHZLastResetDate: nil)
    }

    func quotaHZRemaining(positionHZValue: Int) -> Int {
        let slots = quotaHZCurrentVector.split(separator: ",").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
        guard positionHZValue >= 0, positionHZValue < slots.count else { return 0 }
        return max(slots[positionHZValue], 0)
    }

    mutating func quotaHZConsume(positionHZValue: Int) -> Int {
        var slots = quotaHZCurrentVector.split(separator: ",").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
        while slots.count < Self.quotaHZDefaults.count { slots.append(Self.quotaHZDefaults[slots.count]) }
        guard positionHZValue >= 0, positionHZValue < slots.count else { return 0 }
        let remaining = max(slots[positionHZValue], 0)
        if remaining > 0 { slots[positionHZValue] = remaining - 1 }
        quotaHZCurrentVector = slots.map(String.init).joined(separator: ",")
        return remaining
    }

    mutating func quotaHZResetCurrent() {
        quotaHZCurrentVector = quotaHZDefaultVector
        quotaHZLastResetDate = Calendar.current.startOfDay(for: Date())
    }
}

struct SettingsHZState: Codable, Equatable, Sendable {
    var settingsHZInAppNotificationsEnabled: Bool
    var settingsHZDailyUpdateEnabled: Bool
    var settingsHZLastInAppMessageDate: Date?
    var settingsHZDisclaimerAccepted: Bool
    var settingsHZHasUsedAccurateMode: Bool
    var settingsHZQuoteIndex: Int

    static func defaultHZValue() -> SettingsHZState {
        SettingsHZState(
            settingsHZInAppNotificationsEnabled: true, settingsHZDailyUpdateEnabled: true,
            settingsHZLastInAppMessageDate: nil, settingsHZDisclaimerAccepted: false,
            settingsHZHasUsedAccurateMode: false, settingsHZQuoteIndex: 0
        )
    }
}

struct HealthKitHZState: Codable, Equatable, Sendable {
    var healthKitHZLastSyncDate: Date?
    var healthKitHZSteps: Double?
    var healthKitHZActiveEnergy: Double?
    var healthKitHZBasalEnergy: Double?
    var healthKitHZSleepHours: Double?
    var healthKitHZLatestPulse: Double?
    var healthKitHZDidUpdate: Bool
    var healthKitHZAuthorizationStatus: String

    static func defaultHZValue() -> HealthKitHZState {
        HealthKitHZState(
            healthKitHZLastSyncDate: nil, healthKitHZSteps: nil, healthKitHZActiveEnergy: nil,
            healthKitHZBasalEnergy: nil, healthKitHZSleepHours: nil, healthKitHZLatestPulse: nil,
            healthKitHZDidUpdate: false, healthKitHZAuthorizationStatus: "notDetermined"
        )
    }
}

struct DietChallengeProgressHZRecord: Codable, Equatable, Sendable {
    var dietProgressHZChallengeID: String
    var dietProgressHZStartDate: Date
    var dietProgressHZCheckedMealIDs: Set<String>
    var dietProgressHZFavoriteMealIDs: Set<String>
    var dietProgressHZCompleted: Bool
    var dietProgressHZGroceryChecked: [String: Set<String>]
}

struct InAppMessageHZRecord: Codable, Equatable, Identifiable, Sendable {
    let messageHZID: UUID
    var messageHZTitle: String
    var messageHZBody: String
    var messageHZDate: Date
    var messageHZIsRead: Bool

    var id: UUID { messageHZID }
}

struct RecordsHZSnapshot: Codable, Equatable, Sendable {
    var recordHZRevision: Int
    var profileHZValue: ProfileHZValue
    var onboardingHZValue: OnboardingHZState
    var measurementHZRecords: [MeasurementHZRecord]
    var achievementHZRecords: [AchievementHZRecord]
    var activityTagHZRecords: [ActivityTagHZRecord]
    var habitHZRecords: [HabitHZRecord]
    var habitLogHZRecords: [HabitLogHZRecord]
    var loveProgramHZValue: LoveProgramHZRecord?
    var loveAnswersHZValue: LoveAnswersHZRecord?
    var assessmentResultHZRecords: [AssessmentResultHZRecord]
    var subscriptionHZValue: SubscriptionHZState
    var quotaHZValue: QuotaHZState
    var settingsHZValue: SettingsHZState
    var healthKitHZValue: HealthKitHZState
    var dietProgressHZValue: DietChallengeProgressHZRecord?
    var inAppMessageHZRecords: [InAppMessageHZRecord]
    var contentHZVersion: Int

    static func emptyHZValue() -> RecordsHZSnapshot {
        RecordsHZSnapshot(
            recordHZRevision: 0,
            profileHZValue: .defaultHZValue(),
            onboardingHZValue: .defaultHZValue(),
            measurementHZRecords: [],
            achievementHZRecords: [],
            activityTagHZRecords: RecordsHZSnapshot.defaultActivityTagsHZ,
            habitHZRecords: [],
            habitLogHZRecords: [],
            loveProgramHZValue: nil,
            loveAnswersHZValue: nil,
            assessmentResultHZRecords: [],
            subscriptionHZValue: .defaultHZValue(),
            quotaHZValue: .defaultHZValue(),
            settingsHZValue: .defaultHZValue(),
            healthKitHZValue: .defaultHZValue(),
            dietProgressHZValue: nil,
            inAppMessageHZRecords: [],
            contentHZVersion: ContentHZRepository.contentHZVersion
        )
    }

    static let defaultActivityTagsHZ: [ActivityTagHZRecord] = [
        ActivityTagHZRecord(activityHZID: "resting", activityHZName: "休息", activityHEmoji: "🛀", activityHOrder: 0),
        ActivityTagHZRecord(activityHZID: "afterSleep", activityHZName: "起床后", activityHEmoji: "☕️", activityHOrder: 1),
        ActivityTagHZRecord(activityHZID: "beforeBed", activityHZName: "睡前", activityHEmoji: "😴", activityHOrder: 2),
        ActivityTagHZRecord(activityHZID: "exercising", activityHZName: "锻炼", activityHEmoji: "💪", activityHOrder: 3),
        ActivityTagHZRecord(activityHZID: "jogging", activityHZName: "慢跑", activityHEmoji: "🏃", activityHOrder: 4),
        ActivityTagHZRecord(activityHZID: "working", activityHZName: "工作", activityHEmoji: "💼", activityHOrder: 5)
    ]

    var measurementHZActiveRecords: [MeasurementHZRecord] {
        measurementHZRecords.filter { !$0.measurementHZSoftDeleted }.sorted { $0.measurementHZDate > $1.measurementHZDate }
    }

    var measurementHZTotalCount: Int { measurementHZActiveRecords.count }

    var achievementHZAcquiredIDs: Set<String> { Set(achievementHZRecords.map(\.achievementHZID)) }

    var subscriptionHZEntitled: Bool { subscriptionHZValue.subscriptionHZEntitled(nowHZValue: Date()) }
}
