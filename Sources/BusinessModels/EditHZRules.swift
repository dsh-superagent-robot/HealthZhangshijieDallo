// Architecture: FunctionalCoreShell
// Layer: Domain

import Foundation

enum EditHZRules {
    static func validateHZSnapshot(_ currentHZSnapshot: RecordsHZSnapshot) throws {
        guard currentHZSnapshot.recordHZRevision >= 0 else { throw AppHZError.corruptHZData }
        guard Set(currentHZSnapshot.measurementHZRecords.map(\.measurementHZID)).count == currentHZSnapshot.measurementHZRecords.count else {
            throw AppHZError.duplicateHZID
        }
        guard Set(currentHZSnapshot.habitHZRecords.map(\.habitHZID)).count == currentHZSnapshot.habitHZRecords.count else {
            throw AppHZError.duplicateHZID
        }
        guard currentHZSnapshot.habitHZRecords.allSatisfy({
            !$0.habitHZName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }) else { throw AppHZError.emptyHZName }
        guard currentHZSnapshot.measurementHZRecords.allSatisfy({
            $0.measurementHZPulse >= 0 && $0.measurementHZPulse <= 300
        }) else { throw AppHZError.invalidHZMeasurement }
        guard currentHZSnapshot.profileHZValue.profileHZHeightCm.map({ $0 >= 30 && $0 <= 270 }) ?? true,
              currentHZSnapshot.profileHZValue.profileHZWeightKg.map({ $0 >= 1 && $0 <= 661 }) ?? true else {
            throw AppHZError.invalidHZProfile
        }
    }

    static func applyHZChange(_ commandHZValue: RecordsHZChange, to inputHZValue: RecordsHZSnapshot) throws -> RecordsHZSnapshot {
        try validateHZSnapshot(inputHZValue)
        var nextHZValue = inputHZValue

        switch commandHZValue {
        case .updateProfileHZValue(let profileHZValue):
            guard (profileHZValue.profileHZHeightCm.map { $0 >= 30 && $0 <= 270 }) ?? true,
                  (profileHZValue.profileHZWeightKg.map { $0 >= 1 && $0 <= 661 }) ?? true else {
                throw AppHZError.invalidHZProfile
            }
            nextHZValue.profileHZValue = profileHZValue
            if let profileHZDate = profileHZValue.profileHZBirthDate,
               let profileHZAge = profileHZValue.profileHZAge,
               profileHZAge < 5 || profileHZAge > 120 {
                _ = profileHZDate
                throw AppHZError.invalidHZProfile
            }

        case .updateOnboardingHZValue(let onboardingHZValue):
            nextHZValue.onboardingHZValue = onboardingHZValue

        case .completeOnboardingHZValue(let profileHZValue, let onboardingHZValue):
            nextHZValue.profileHZValue = profileHZValue
            nextHZValue.onboardingHZValue = onboardingHZValue

        case .addMeasurementHZRecord(var measurementHZRecord):
            guard measurementHZRecord.measurementHZPulse >= 40, measurementHZRecord.measurementHZPulse <= 240 else {
                throw AppHZError.invalidHZMeasurement
            }
            if nextHZValue.measurementHZRecords.contains(where: { $0.measurementHZID == measurementHZRecord.measurementHZID }) {
                throw AppHZError.duplicateHZID
            }
            measurementHZRecord.measurementHZSoftDeleted = false
            nextHZValue.measurementHZRecords.append(measurementHZRecord)
            let newlyEarnedHZValue = AchievementHZEngine.newlyEarnedHZ(
                totalHZCount: nextHZValue.measurementHZTotalCount,
                existingHZIDs: nextHZValue.achievementHZAcquiredIDs,
                dateHZValue: measurementHZRecord.measurementHZDate
            )
            nextHZValue.achievementHZRecords.append(contentsOf: newlyEarnedHZValue)

        case .updateMeasurementHZRecord(let measurementHZRecord):
            guard let indexHZValue = nextHZValue.measurementHZRecords.firstIndex(where: { $0.measurementHZID == measurementHZRecord.measurementHZID }) else {
                throw AppHZError.notHZFound
            }
            nextHZValue.measurementHZRecords[indexHZValue] = measurementHZRecord

        case .deleteMeasurementHZRecord(let measurementHZID):
            guard let indexHZValue = nextHZValue.measurementHZRecords.firstIndex(where: { $0.measurementHZID == measurementHZID }) else {
                throw AppHZError.notHZFound
            }
            nextHZValue.measurementHZRecords[indexHZValue].measurementHZSoftDeleted = true

        case .unlockAchievementHZRecord(let achievementHZRecord):
            if !nextHZValue.achievementHZAcquiredIDs.contains(achievementHZRecord.achievementHZID) {
                nextHZValue.achievementHZRecords.append(achievementHZRecord)
            }

        case .saveHabitHZRecord(var habitHZRecord):
            habitHZRecord.habitHZName = habitHZRecord.habitHZName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !habitHZRecord.habitHZName.isEmpty else { throw AppHZError.emptyHZName }
            if let indexHZValue = nextHZValue.habitHZRecords.firstIndex(where: { $0.habitHZID == habitHZRecord.habitHZID }) {
                nextHZValue.habitHZRecords[indexHZValue] = habitHZRecord
            } else {
                nextHZValue.habitHZRecords.append(habitHZRecord)
            }
            nextHZValue.habitLogHZRecords.removeAll { $0.habitLogHZHabitID == habitHZRecord.habitHZID && $0.habitLogHZDate < habitHZRecord.habitHZStartDate }

        case .deleteHabitHZRecord(let habitHZID):
            guard nextHZValue.habitHZRecords.contains(where: { $0.habitHZID == habitHZID }) else {
                throw AppHZError.notHZFound
            }
            nextHZValue.habitHZRecords.removeAll { $0.habitHZID == habitHZID }
            nextHZValue.habitLogHZRecords.removeAll { $0.habitLogHZHabitID == habitHZID }

        case .setHabitLogHZRecord(var habitLogHZRecord):
            guard nextHZValue.habitHZRecords.contains(where: { $0.habitHZID == habitLogHZRecord.habitLogHZHabitID }) else {
                throw AppHZError.notHZFound
            }
            habitLogHZRecord.habitLogHZDate = Calendar.current.startOfDay(for: habitLogHZRecord.habitLogHZDate)
            if let indexHZValue = nextHZValue.habitLogHZRecords.firstIndex(where: {
                $0.habitLogHZHabitID == habitLogHZRecord.habitLogHZHabitID
                    && Calendar.current.isDate($0.habitLogHZDate, inSameDayAs: habitLogHZRecord.habitLogHZDate)
            }) {
                nextHZValue.habitLogHZRecords[indexHZValue] = habitLogHZRecord
            } else {
                nextHZValue.habitLogHZRecords.append(habitLogHZRecord)
            }

        case .saveLoveProgramHZRecord(let loveProgramHZRecord):
            guard loveProgramHZRecord.loveProgramHZChallenges.count <= 70 else { throw AppHZError.invalidHZProfile }
            nextHZValue.loveProgramHZValue = loveProgramHZRecord

        case .saveLoveAnswersHZRecord(let loveAnswersHZRecord):
            nextHZValue.loveAnswersHZValue = loveAnswersHZRecord

        case .saveAssessmentHZRecord(let assessmentHZRecord):
            nextHZValue.assessmentResultHZRecords.append(assessmentHZRecord)

        case .deleteAssessmentHZRecords:
            nextHZValue.assessmentResultHZRecords.removeAll()

        case .updateSubscriptionHZState(let subscriptionHZState):
            nextHZValue.subscriptionHZValue = subscriptionHZState

        case .updateQuotaHZState(let quotaHZState):
            nextHZValue.quotaHZValue = quotaHZState

        case .updateSettingsHZState(let settingsHZState):
            nextHZValue.settingsHZValue = settingsHZState

        case .updateHealthKitHZState(let healthKitHZState):
            nextHZValue.healthKitHZValue = healthKitHZState

        case .startDietHZChallenge(let dietChallengeProgressHZRecord):
            nextHZValue.dietProgressHZValue = dietChallengeProgressHZRecord

        case .updateDietHZProgress(let dietChallengeProgressHZRecord):
            nextHZValue.dietProgressHZValue = dietChallengeProgressHZRecord

        case .saveInAppMessageHZRecord(let inAppMessageHZRecord):
            if let indexHZValue = nextHZValue.inAppMessageHZRecords.firstIndex(where: { $0.messageHZID == inAppMessageHZRecord.messageHZID }) {
                nextHZValue.inAppMessageHZRecords[indexHZValue] = inAppMessageHZRecord
            } else {
                nextHZValue.inAppMessageHZRecords.append(inAppMessageHZRecord)
                if nextHZValue.inAppMessageHZRecords.count > 30 {
                    nextHZValue.inAppMessageHZRecords = Array(nextHZValue.inAppMessageHZRecords.suffix(30))
                }
            }

        case .clearAllHZData:
            let clearedHZValue = RecordsHZSnapshot.emptyHZValue()
            nextHZValue = clearedHZValue
            nextHZValue.recordHZRevision = inputHZValue.recordHZRevision
            nextHZValue.onboardingHZValue.onboardingHZCompleted = true
            nextHZValue.onboardingHZValue.onboardingHZStage = .finishedHZStage
        }

        return nextHZValue
    }
}

enum AchievementHZEngine {
    static let thresholdsHZ: [Int] = [1, 3, 5, 7, 9, 11, 15, 19, 24, 30, 36, 42, 50, 58, 64, 80]

    static func identifierHZ(for thresholdHZValue: Int) -> String {
        "\(thresholdHZValue) \(thresholdHZValue == 1 ? "measure" : "measures")"
    }

    static func thresholdHZ(for identifierHZValue: String) -> Int? {
        Int(identifierHZValue.split(separator: " ").first ?? "")
    }

    static func groupHZ(for thresholdHZValue: Int) -> String {
        switch thresholdHZValue {
        case ...7: "青铜"
        case ...19: "白银"
        case ...42: "黄金"
        default: "铂金"
        }
    }

    static func levelHZ(for thresholdHZValue: Int) -> String {
        switch thresholdHZValue {
        case ...7: "入门"
        case ...19: "达人"
        case ...42: "冠军"
        default: "英雄"
        }
    }

    static func newlyEarnedHZ(totalHZCount: Int, existingHZIDs: Set<String>, dateHZValue: Date) -> [AchievementHZRecord] {
        thresholdsHZ.filter { totalHZCount >= $0 }.compactMap { thresholdHZValue in
            let identifierHZValue = identifierHZ(for: thresholdHZValue)
            guard !existingHZIDs.contains(identifierHZValue) else { return nil }
            return AchievementHZRecord(achievementHZID: identifierHZValue, achievementHZEarnedDate: dateHZValue)
        }
    }

    static func nextAchievementHZ(totalHZCount: Int) -> Int? {
        thresholdsHZ.first { $0 > totalHZCount }
    }

    static func streakHZ(measurementDatesHZ: [Date]) -> Int {
        let calendarHZValue = Calendar.current
        let daysHZValue = Set(measurementDatesHZ.map { calendarHZValue.startOfDay(for: $0) })
        guard !daysHZValue.isEmpty else { return 0 }
        var streakHZValue = 0
        var cursorHZValue = calendarHZValue.startOfDay(for: Date())
        if !daysHZValue.contains(cursorHZValue) {
            guard let yesterdayHZValue = calendarHZValue.date(byAdding: .day, value: -1, to: cursorHZValue),
                  daysHZValue.contains(yesterdayHZValue) else { return 0 }
            cursorHZValue = yesterdayHZValue
        }
        while daysHZValue.contains(cursorHZValue) {
            streakHZValue += 1
            guard let previousHZValue = calendarHZValue.date(byAdding: .day, value: -1, to: cursorHZValue) else { break }
            cursorHZValue = previousHZValue
        }
        return streakHZValue
    }

    static func longestStreakHZ(measurementDatesHZ: [Date]) -> Int {
        let calendarHZValue = Calendar.current
        let daysHZValue = Set(measurementDatesHZ.map { calendarHZValue.startOfDay(for: $0) }).sorted()
        var longestHZValue = 0
        var currentHZValue = 0
        var previousHZValue: Date?
        for dayHZValue in daysHZValue {
            if let previousHZValue,
               let expectedHZValue = calendarHZValue.date(byAdding: .day, value: 1, to: previousHZValue),
               calendarHZValue.isDate(expectedHZValue, inSameDayAs: dayHZValue) {
                currentHZValue += 1
            } else {
                currentHZValue = 1
            }
            longestHZValue = max(longestHZValue, currentHZValue)
            previousHZValue = dayHZValue
        }
        return longestHZValue
    }
}
