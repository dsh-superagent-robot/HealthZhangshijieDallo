import XCTest
@testable import HealthZhangshijieDallo

final class CoreContentHZTests: XCTestCase {
    func testGradingTablesHZ() {
        let tablesHZ = ContentHZRepository.gradingHZContent.tablesHZ
        XCTAssertEqual(tablesHZ.count, 13)
        XCTAssertEqual(tablesHZ.values.reduce(0) { $0 + $1.gradeRowsHZ.count }, 56)
        for (keyHZ, tableHZ) in tablesHZ {
            var coveredHZ = Set<Int>()
            for rowHZ in tableHZ.gradeRowsHZ {
                XCTAssertEqual(rowHZ.gradeHZMale.count, tableHZ.gradeTiersHZNames.count, keyHZ)
                XCTAssertEqual(rowHZ.gradeHZFemale.count, tableHZ.gradeTiersHZNames.count, keyHZ)
                coveredHZ.formUnion(rowHZ.gradeHZAgeLower...rowHZ.gradeHZAgeUpper)
            }
            XCTAssertEqual(coveredHZ.count, 151, keyHZ)
        }
        XCTAssertEqual(tablesHZ["diastolic"]?.gradeRowsHZ.first?.gradeHZMale.first?.gradeHZLower, 0)
    }

    func testTestCatalogHZ() throws {
        let catalogHZ = try XCTUnwrap(ContentHZRepository.testCatalogHZ)
        XCTAssertEqual(catalogHZ.testCatalogHZGroups.reduce(0) { $0 + $1.testGroupHZTestIDs.count }, 23)
        let visibleTestsHZ = catalogHZ.testCatalogHZTests.filter { $0.testHZGroup != "internal" }
        XCTAssertEqual(visibleTestsHZ.count, 23)
        XCTAssertEqual(visibleTestsHZ.reduce(0) { $0 + $1.testHZQuestions.count }, 410)
        XCTAssertEqual(visibleTestsHZ.reduce(0) { $0 + $1.testHZQuestions.reduce(0) { $0 + $1.testQuestionHZAnswers.count } }, 1624)
        XCTAssertEqual(catalogHZ.testCatalogHZRisk.riskTestHZSteps.count, 11)
        XCTAssertEqual(catalogHZ.testCatalogHZHeartHealth.heartHealthTestHZSteps.count, 6)
        XCTAssertEqual(catalogHZ.testCatalogHZHeartHealth.heartHealthTestHZSteps[3].riskStepHZDuration, 60)
        XCTAssertEqual(catalogHZ.testCatalogHZHeartHealth.heartHealthTestHZSteps[5].riskStepHZQuestionnaireID, 100)
        XCTAssertEqual(catalogHZ.testCatalogHZTests.first { $0.testHZID == 100 }?.testHZQuestions.count, 10)
    }

    func testDietCatalogHZ() throws {
        let catalogHZ = try XCTUnwrap(ContentHZRepository.dietCatalogHZ)
        XCTAssertEqual(catalogHZ.dietCatalogHZDietMethods.count, 7)
        XCTAssertEqual(catalogHZ.dietCatalogHZChallenges.count, 9)
        XCTAssertEqual(catalogHZ.dietCatalogHZDays.count, 84)
        XCTAssertEqual(catalogHZ.dietCatalogHZDays.reduce(0) { $0 + $1.dietDayHZMeals.count }, 252)
        XCTAssertEqual(catalogHZ.dietCatalogHZRecipes.count, 21)
        XCTAssertEqual(catalogHZ.dietCatalogHZRecipes.reduce(0) { $0 + $1.recipeHZIngredients.count }, 164)
        XCTAssertEqual(catalogHZ.dietCatalogHZRecipes.reduce(0) { $0 + $1.recipeHZCalories }, 6514)
        XCTAssertEqual(catalogHZ.dietCatalogHZCategories.count, 13)
        XCTAssertEqual(catalogHZ.dietCatalogHZUnits.count, 26)
        XCTAssertEqual(catalogHZ.dietCatalogHZRawIngredients.count, 401)
        XCTAssertEqual(catalogHZ.dietCatalogHZCookware.count, 9)
        XCTAssertEqual(catalogHZ.dietCatalogHZPreparationStates.count, 44)
        XCTAssertEqual(Set(catalogHZ.dietCatalogHZRecipes.flatMap { $0.recipeHZIngredients.map(\.recipeIngredientHZName) }).count, 63)
        XCTAssertEqual(Set(catalogHZ.dietCatalogHZRecipes.flatMap { $0.recipeHZIngredients.map(\.recipeIngredientHZID) }).count, 164)
    }

    func testEditorialContentHZ() throws {
        XCTAssertEqual(ContentHZRepository.dailyAdviceHZ.count, 20)
        XCTAssertEqual(ContentHZRepository.heartFactsHZ.count, 50)
        XCTAssertEqual(ContentHZRepository.articlesHZ.count, 4)
        XCTAssertTrue(ContentHZRepository.articlesHZ.allSatisfy { $0.articleHZPages.count == 4 })
        let loveHZ = try XCTUnwrap(ContentHZRepository.loveChallengesHZ)
        XCTAssertEqual(loveHZ.loveChallengesHZDys.count, 14)
        XCTAssertEqual(loveHZ.loveChallengesHZDys.reduce(0) { $0 + $1.loveDayHZChallenges.count }, 70)
        let titlesHZ = loveHZ.loveChallengesHZDys.flatMap { $0.loveDayHZChallenges.map(\.loveChallengeTitleHZText) }
        XCTAssertEqual(Set(titlesHZ).count, 70)
    }
}

final class CoreLogicHZTests: XCTestCase {
    private func profileHZ(ageHZ: Int, sexHZ: SexHZValue = .maleHZValue) -> ProfileHZValue {
        ProfileHZValue(
            profileHZSex: sexHZ,
            profileHZBirthDate: Calendar.current.date(byAdding: .year, value: -ageHZ, to: Date()),
            profileHZHeightCm: 175,
            profileHZWeightKg: 70,
            profileHUsesMetric: true,
            profileHZHealthKitRequested: false
        )
    }

    func testPulseGradingHZ() {
        let maleHZ = profileHZ(ageHZ: 30)
        XCTAssertEqual(GradeHZEngine.gradeHZ(metricHZValue: .pulseHZMetric, valueHZValue: 70, profileHZValue: maleHZ)?.gradeHZTier, .normalHZTier)
        XCTAssertEqual(GradeHZEngine.gradeHZ(metricHZValue: .pulseHZMetric, valueHZValue: 58, profileHZValue: maleHZ)?.gradeHZTier, .lowHZTier)
        let femaleHZ = profileHZ(ageHZ: 30, sexHZ: .femaleHZValue)
        XCTAssertEqual(GradeHZEngine.gradeHZ(metricHZValue: .pulseHZMetric, valueHZValue: 58, profileHZValue: femaleHZ)?.gradeHZTier, .normalHZTier)
        XCTAssertEqual(GradeHZEngine.gradeHZ(metricHZValue: .pulseHZMetric, valueHZValue: 110, profileHZValue: maleHZ)?.gradeHZTier, .highHZTier)
        XCTAssertEqual(GradeHZEngine.gradeHZ(metricHZValue: .pulseHZMetric, valueHZValue: 20, profileHZValue: maleHZ)?.gradeHZTier, .lowHZTier)
    }

    func testOtherTablesHZ() {
        let profileHZValue = profileHZ(ageHZ: 50)
        XCTAssertEqual(GradeHZEngine.gradeHZ(metricHZValue: .systemHZMetric, valueHZValue: 75, profileHZValue: profileHZValue)?.gradeHZTier, .normalHZTier)
        XCTAssertEqual(GradeHZEngine.bloodPressureGradeHZ(systolicHZValue: 135, profileHZValue: profileHZValue)?.gradeHZTier, .elevatedHZTier)
        XCTAssertEqual(GradeHZEngine.gradeHZ(metricHZValue: .oxygenHZMetric, valueHZValue: 97, profileHZValue: profileHZValue)?.gradeHZTier, .normalHZTier)
        XCTAssertNil(GradeHZEngine.gradeHZ(metricHZValue: .pulseHZMetric, valueHZValue: 70, profileHZValue: ProfileHZValue.defaultHZValue()))
    }

    func testAchievementsHZ() {
        XCTAssertEqual(AchievementHZEngine.identifierHZ(for: 1), "1 measure")
        XCTAssertEqual(AchievementHZEngine.identifierHZ(for: 3), "3 measures")
        XCTAssertEqual(AchievementHZEngine.thresholdsHZ.count, 16)
        let earnedHZ = AchievementHZEngine.newlyEarnedHZ(totalHZCount: 11, existingHZIDs: [], dateHZValue: Date())
        XCTAssertEqual(earnedHZ.map(\.achievementHZID), ["1 measure", "3 measures", "5 measures", "7 measures", "9 measures", "11 measures"])
        let againHZ = AchievementHZEngine.newlyEarnedHZ(totalHZCount: 11, existingHZIDs: Set(earnedHZ.map(\.achievementHZID)), dateHZValue: Date())
        XCTAssertTrue(againHZ.isEmpty)
        let calendarHZ = Calendar.current
        let datesHZ = [0, 1, 2, 4].map { calendarHZ.date(byAdding: .day, value: -$0, to: Date())! }
        XCTAssertEqual(AchievementHZEngine.streakHZ(measurementDatesHZ: datesHZ), 3)
        XCTAssertEqual(AchievementHZEngine.longestStreakHZ(measurementDatesHZ: datesHZ), 3)
    }

    func testQuotaHZ() {
        var quotaHZ = QuotaHZState.defaultHZValue()
        XCTAssertEqual(quotaHZ.quotaHZRemaining(positionHZValue: 0), 3)
        XCTAssertEqual(quotaHZ.quotaHZConsume(positionHZValue: 0), 3)
        XCTAssertEqual(quotaHZ.quotaHZRemaining(positionHZValue: 0), 2)
        quotaHZ.quotaHZResetCurrent()
        XCTAssertEqual(quotaHZ.quotaHZRemaining(positionHZValue: 0), 3)
        XCTAssertEqual(quotaHZ.quotaHZRemaining(positionHZValue: 9), 1)
    }

    func testTestScoringHZ() throws {
        let catalogHZ = try XCTUnwrap(ContentHZRepository.testCatalogHZ)
        let burnoutHZ = try XCTUnwrap(catalogHZ.testCatalogHZTests.first { $0.testHZID == 8 })
        let maxAnswersHZ = Array(repeating: 4, count: burnoutHZ.testHZQuestions.count)
        XCTAssertEqual(TestScoringHZ.scoreHZ(testHZValue: burnoutHZ, answersHZValue: maxAnswersHZ).scoreHZValue, 84)
        let depressionHZ = try XCTUnwrap(catalogHZ.testCatalogHZTests.first { $0.testHZID == 4 })
        let allHighHZ = Array(repeating: 2, count: depressionHZ.testHZQuestions.count)
        let scoredHZ = TestScoringHZ.scoreHZ(testHZValue: depressionHZ, answersHZValue: allHighHZ)
        XCTAssertEqual(scoredHZ.scoreHZValue, 30)
        XCTAssertEqual(scoredHZ.resultHZValue?.testResultHZTitle, "高度")
    }

    func testCipherHZ() throws {
        let plainHZ = Data("脉迹订阅状态".utf8)
        let sealedHZ = try SubscriptionHZCipher.sealHZ(plainHZ)
        XCTAssertNotEqual(sealedHZ, plainHZ)
        XCTAssertEqual(try SubscriptionHZCipher.openHZ(sealedHZ), plainHZ)
    }

    func testDietConversionHZ() {
        XCTAssertEqual(DietContentHZ.conversionFactorHZ(fromHZValue: "tablespoon", toHZValue: "milliliter"), 14.7868)
        XCTAssertEqual(DietContentHZ.displayQuantityHZ(quantityHZValue: 100, unitHZValue: "gram", usesMetricHZValue: false), "3.5 盎司")
    }

    func testFunctionalCoreDoesNotCommitHZ() async throws {
        let fileHZ = FileManager.default.temporaryDirectory.appendingPathComponent("hz-core-\(UUID().uuidString).json")
        let repositoryHZ = FileHZStorage(fileHZURL: fileHZ)
        let featureHZ = RecordsHZAssembly.makeHZFeature(dataHZRepository: repositoryHZ)
        let initialHZ = try await featureHZ.loadHZSnapshot()
        let effectHZ = try FunctionalHZCore.planHZValue(.updateOnboardingHZValue(OnboardingHZState(onboardingHZCompleted: true, onboardingHZStage: .finishedHZStage, onboardingHZProfileIntroSeen: true)), fromHZSource: initialHZ)
        guard case .commitHZChange(_, let expectedHZRevision) = effectHZ else { return XCTFail("缺少提交描述") }
        XCTAssertEqual(expectedHZRevision, 0)
        let unchangedHZ = try await repositoryHZ.loadHZSnapshot()
        XCTAssertEqual(unchangedHZ.recordHZRevision, 0)
        XCTAssertFalse(unchangedHZ.onboardingHZValue.onboardingHZCompleted)
    }

    func testFileStorageHZ() async throws {
        let fileHZ = FileManager.default.temporaryDirectory.appendingPathComponent("hz-storage-\(UUID().uuidString).json")
        let storageHZ = FileHZStorage(fileHZURL: fileHZ)
        let emptyHZ = try await storageHZ.loadHZSnapshot()
        var nextHZ = emptyHZ
        nextHZ.onboardingHZValue.onboardingHZCompleted = true
        let savedHZ = try await storageHZ.commitHZChange(nextHZ, expectedHZRevision: 0)
        XCTAssertEqual(savedHZ.recordHZRevision, 1)
        let reloadedHZ = try await storageHZ.loadHZSnapshot()
        XCTAssertEqual(reloadedHZ.recordHZRevision, 1)
        XCTAssertTrue(reloadedHZ.onboardingHZValue.onboardingHZCompleted)
        do {
            _ = try await storageHZ.commitHZChange(nextHZ, expectedHZRevision: 0)
            XCTFail("应检测到版本冲突")
        } catch {
            XCTAssertEqual(error as? AppHZError, .conflictHZValue)
        }
        try? FileManager.default.removeItem(at: fileHZ)
    }
}
