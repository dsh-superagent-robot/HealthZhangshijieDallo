import XCTest

@MainActor
final class NavigationUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func snapshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func launchSeeded(_ app: XCUIApplication, extra: [String] = []) {
        app.launchArguments = ["-HZUITestReset", "-HZSeedDemo", "-HZPremiumPreview", "-HZSuppressAchievementToast"] + extra
        app.launch()
        XCTAssertTrue(app.buttons["openSettings"].waitForExistence(timeout: 20))
    }

    private func openSettings(_ app: XCUIApplication) {
        app.buttons["openSettings"].tap()
        XCTAssertTrue(app.navigationBars["设置"].waitForExistence(timeout: 12))
    }

    private func scrollTo(_ element: XCUIElement, in app: XCUIApplication, attempts: Int = 5) {
        for _ in 0..<attempts where !element.isHittable {
            app.swipeUp()
        }
    }

    func testOnboardingSkipPath() {
        let app = XCUIApplication()
        app.launchArguments = ["-HZUITestReset"]
        app.launch()
        XCTAssertTrue(app.staticTexts["更懂你的心跳"].waitForExistence(timeout: 15))
        snapshot("01-onboarding-welcome")
        app.buttons["onboardingContinue"].tap()
        XCTAssertTrue(app.buttons["onboardingLater"].waitForExistence(timeout: 8))
        snapshot("02-onboarding-profile")
        app.buttons["onboardingLater"].tap()
        XCTAssertTrue(app.buttons["onboardingSkipNotifications"].waitForExistence(timeout: 8))
        snapshot("03-onboarding-notifications")
        app.buttons["onboardingSkipNotifications"].tap()
        XCTAssertTrue(app.buttons["openSettings"].waitForExistence(timeout: 12))
        snapshot("04-dashboard-first-use")
    }

    func testMeasurementResultFlow() {
        let app = XCUIApplication()
        launchSeeded(app, extra: ["-HZSimulateCamera", "-HZFastSynthetic"])
        XCTAssertEqual(app.navigationBars.count, 0)
        snapshot("05-dashboard-populated")
        app.buttons["heroMeasurementCard"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["测量你的心跳"].waitForExistence(timeout: 10))
        XCTAssertEqual(app.navigationBars.count, 1)
        XCTAssertFalse(app.buttons["tabDashboard"].isHittable)
        snapshot("06-measure-types")
        app.buttons["fastMeasureCard"].tap()
        XCTAssertTrue(app.buttons["轻触开始测量"].waitForExistence(timeout: 10))
        XCTAssertEqual(app.navigationBars.count, 0)
        snapshot("07-measure-capture-ready")
        app.buttons["轻触开始测量"].tap()
        XCTAssertTrue(app.staticTexts["心率与变异性"].waitForExistence(timeout: 25))
        snapshot("08-result-summary")
        app.buttons["继续"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["详细信息"].waitForExistence(timeout: 10))
        snapshot("09-result-details")
        app.buttons["继续"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["为这次测量添加一点背景"].waitForExistence(timeout: 10))
        snapshot("10-add-data")
        app.buttons["继续"].firstMatch.tap()
        XCTAssertTrue(app.buttons["openSettings"].waitForExistence(timeout: 12))
    }

    func testTestsTabFlow() {
        let app = XCUIApplication()
        launchSeeded(app)
        app.buttons["tabTests"].tap()
        XCTAssertTrue(app.staticTexts["心理与健康测试"].waitForExistence(timeout: 10))
        snapshot("11-tests-tab")
        app.buttons["testGroup_stress"].tap()
        XCTAssertTrue(app.buttons["testRow_8"].waitForExistence(timeout: 10))
        snapshot("12-test-group")
        app.buttons["testRow_8"].tap()
        XCTAssertTrue(app.buttons["startTestButton"].waitForExistence(timeout: 10))
        snapshot("13-test-intro")
        app.buttons["startTestButton"].tap()
        XCTAssertTrue(app.buttons["我已知晓"].waitForExistence(timeout: 10))
        snapshot("14-test-disclaimer")
        app.buttons["我已知晓"].tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "第 1 /")).firstMatch.waitForExistence(timeout: 10))
        snapshot("15-test-question")
    }

    func testSettingsAndWidgetFlow() {
        let app = XCUIApplication()
        launchSeeded(app)
        openSettings(app)
        snapshot("16-settings")
        let widget = app.staticTexts["小组件"].firstMatch
        scrollTo(widget, in: app)
        widget.tap()
        XCTAssertTrue(app.staticTexts["如何把小组件添加到主屏幕"].waitForExistence(timeout: 10))
        snapshot("17-widget-guide")
        app.buttons["关闭"].firstMatch.tap()
        XCTAssertTrue(app.navigationBars["设置"].waitForExistence(timeout: 8))
    }

    func testHabitsFlow() {
        let app = XCUIApplication()
        launchSeeded(app)
        openSettings(app)
        let entry = app.staticTexts["习惯追踪"].firstMatch
        scrollTo(entry, in: app)
        entry.tap()
        XCTAssertTrue(app.navigationBars["习惯追踪"].waitForExistence(timeout: 12))
        snapshot("18-habits")
        app.buttons["addHabitInline"].tap()
        XCTAssertTrue(app.navigationBars["新建习惯"].waitForExistence(timeout: 10))
        snapshot("19-habit-editor")
    }

    func testSelfLoveFlow() {
        let app = XCUIApplication()
        launchSeeded(app)
        openSettings(app)
        let entry = app.staticTexts["自爱计划"].firstMatch
        scrollTo(entry, in: app)
        entry.tap()
        XCTAssertTrue(app.staticTexts["培养好习惯"].waitForExistence(timeout: 12))
        snapshot("20-self-love-empty")
        let startProgram = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "新建 14 天计划")).firstMatch
        XCTAssertTrue(startProgram.waitForExistence(timeout: 8))
        startProgram.tap()
        let introContinue = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "开始")).firstMatch
        XCTAssertTrue(introContinue.waitForExistence(timeout: 10))
        snapshot("21-self-love-intro")
        introContinue.tap()
        let optionLabels = ["克服恐惧", "当然", "上周", "非常重要"]
        for index in 0..<4 {
            let option = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", optionLabels[index])).firstMatch
            XCTAssertTrue(option.waitForExistence(timeout: 8))
            option.tap()
            let next = app.buttons.matching(NSPredicate(format: "label == %@", index == 3 ? "完成" : "下一题")).firstMatch
            XCTAssertTrue(next.waitForExistence(timeout: 8))
            next.tap()
        }
        let ready = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "开始吧")).firstMatch
        XCTAssertTrue(ready.waitForExistence(timeout: 12))
        snapshot("22-self-love-ready")
        ready.tap()
        XCTAssertTrue(app.staticTexts["14 天自爱计划"].waitForExistence(timeout: 10))
        snapshot("23-self-love-calendar")
    }

    func testDietFlow() {
        let app = XCUIApplication()
        launchSeeded(app)
        app.buttons["tabTests"].tap()
        XCTAssertTrue(app.staticTexts["心理与健康测试"].waitForExistence(timeout: 10))
        let nutrition = app.buttons["nutritionCard"]
        scrollTo(nutrition, in: app)
        XCTAssertTrue(nutrition.waitForExistence(timeout: 10))
        nutrition.tap()
        XCTAssertTrue(app.staticTexts["选择饮食挑战"].waitForExistence(timeout: 10))
        snapshot("24-diet-selection")
        app.buttons["dietChallenge_mediterranean7"].tap()
        XCTAssertTrue(app.staticTexts["购物日"].waitForExistence(timeout: 10))
        snapshot("25-diet-challenge")
        app.buttons["开始挑战"].tap()
        XCTAssertTrue(app.buttons["开始"].waitForExistence(timeout: 10))
        app.buttons["开始"].tap()
        XCTAssertTrue(app.buttons["shoppingDayCard"].waitForExistence(timeout: 10))
        snapshot("26-diet-active")
        app.buttons["shoppingDayCard"].tap()
        XCTAssertTrue(app.staticTexts["第 1 天购物清单"].waitForExistence(timeout: 10))
        snapshot("27-shopping-list")
    }

    func testArticleFlow() {
        let app = XCUIApplication()
        launchSeeded(app)
        app.buttons["tabTests"].tap()
        XCTAssertTrue(app.staticTexts["心理与健康测试"].waitForExistence(timeout: 10))
        let article = app.buttons["article_fish"]
        scrollTo(article, in: app, attempts: 6)
        XCTAssertTrue(article.isHittable)
        article.tap()
        XCTAssertTrue(app.staticTexts["健康文章"].waitForExistence(timeout: 10))
        snapshot("28-article-reader")
    }
    func testQuestionnaireResultFlow() {
        let app = XCUIApplication()
        launchSeeded(app)
        app.buttons["tabTests"].tap()
        XCTAssertTrue(app.staticTexts["心理与健康测试"].waitForExistence(timeout: 10))
        app.buttons["testGroup_stress"].tap()
        let row = app.buttons["testRow_27"]
        scrollTo(row, in: app)
        XCTAssertTrue(row.waitForExistence(timeout: 8))
        row.tap()
        XCTAssertTrue(app.buttons["startTestButton"].waitForExistence(timeout: 10))
        app.buttons["startTestButton"].tap()
        if app.buttons["我已知晓"].waitForExistence(timeout: 6) {
            app.buttons["我已知晓"].tap()
        }
        for index in 0..<11 {
            let option = app.buttons["从不"].firstMatch
            XCTAssertTrue(option.waitForExistence(timeout: 8))
            option.tap()
            let next = app.buttons.matching(NSPredicate(format: "label == %@", index == 10 ? "提交" : "下一题")).firstMatch
            XCTAssertTrue(next.waitForExistence(timeout: 8))
            next.tap()
        }
        XCTAssertTrue(app.buttons["完成"].waitForExistence(timeout: 10))
        snapshot("29-test-result")
    }

    func testPaywallAndRetentionFlow() {
        let app = XCUIApplication()
        app.launchArguments = ["-HZUITestReset", "-HZSeedDemo", "-HZSuppressAchievementToast"]
        app.launch()
        XCTAssertTrue(app.buttons["premiumBanner"].waitForExistence(timeout: 20))
        app.buttons["premiumBanner"].tap()
        XCTAssertTrue(app.staticTexts["脉迹高级版"].waitForExistence(timeout: 10))
        snapshot("30-paywall")
        app.buttons["关闭优惠"].tap()
        XCTAssertTrue(app.staticTexts["等等，先别走"].waitForExistence(timeout: 10))
        snapshot("31-retention-level1")
        app.buttons["再看看"].tap()
        XCTAssertTrue(app.staticTexts["我们真的不想和你告别"].waitForExistence(timeout: 8))
        snapshot("32-retention-level2")
        app.buttons["再看看"].tap()
        XCTAssertTrue(app.staticTexts["最后的机会"].waitForExistence(timeout: 8))
        snapshot("33-retention-level3")
    }

}
