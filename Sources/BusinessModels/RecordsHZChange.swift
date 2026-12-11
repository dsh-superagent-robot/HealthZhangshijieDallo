// Architecture: FunctionalCoreShell
// Layer: Domain

import Foundation

enum RecordsHZChange: Codable, Equatable, Sendable {
    case updateProfileHZValue(ProfileHZValue)
    case updateOnboardingHZValue(OnboardingHZState)
    case completeOnboardingHZValue(ProfileHZValue, OnboardingHZState)
    case addMeasurementHZRecord(MeasurementHZRecord)
    case updateMeasurementHZRecord(MeasurementHZRecord)
    case deleteMeasurementHZRecord(UUID)
    case unlockAchievementHZRecord(AchievementHZRecord)
    case saveHabitHZRecord(HabitHZRecord)
    case deleteHabitHZRecord(UUID)
    case setHabitLogHZRecord(HabitLogHZRecord)
    case saveLoveProgramHZRecord(LoveProgramHZRecord)
    case saveLoveAnswersHZRecord(LoveAnswersHZRecord)
    case saveAssessmentHZRecord(AssessmentResultHZRecord)
    case deleteAssessmentHZRecords
    case updateSubscriptionHZState(SubscriptionHZState)
    case updateQuotaHZState(QuotaHZState)
    case updateSettingsHZState(SettingsHZState)
    case updateHealthKitHZState(HealthKitHZState)
    case startDietHZChallenge(DietChallengeProgressHZRecord)
    case updateDietHZProgress(DietChallengeProgressHZRecord)
    case saveInAppMessageHZRecord(InAppMessageHZRecord)
    case clearAllHZData
}
