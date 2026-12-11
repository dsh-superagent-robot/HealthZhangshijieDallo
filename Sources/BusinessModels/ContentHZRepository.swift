// Architecture: FunctionalCoreShell
// Layer: Data

import Foundation

struct GradeRangeHZContent: Codable, Sendable, Equatable {
    let gradeHZLower: Int
    let gradeHZUpper: Int

    enum CodingKeys: String, CodingKey {
        case gradeHZLower = "lower"
        case gradeHZUpper = "upper"
    }
}

struct GradeRowHZContent: Codable, Sendable, Equatable {
    let gradeHZAgeLower: Int
    let gradeHZAgeUpper: Int
    let gradeHZMale: [GradeRangeHZContent]
    let gradeHZFemale: [GradeRangeHZContent]

    enum CodingKeys: String, CodingKey {
        case gradeHZAgeLower = "ageLower"
        case gradeHZAgeUpper = "ageUpper"
        case gradeHZMale = "male"
        case gradeHZFemale = "female"
    }
}

struct GradeTableHZContent: Codable, Sendable, Equatable {
    let gradeTiersHZNames: [String]
    let gradeRowsHZ: [GradeRowHZContent]

    enum CodingKeys: String, CodingKey {
        case gradeTiersHZNames = "tiers"
        case gradeRowsHZ = "rows"
    }
}

struct GradeContentHZ: Codable, Sendable {
    let tablesHZ: [String: GradeTableHZContent]

    enum CodingKeys: String, CodingKey {
        case tablesHZ = "tables"
    }
}

struct ArticlePageHZContent: Codable, Sendable, Equatable {
    let articlePageHZText: String
    let articlePageHZImage: String

    enum CodingKeys: String, CodingKey {
        case articlePageHZText = "text"
        case articlePageHZImage = "image"
    }
}

struct ArticleHZContent: Codable, Sendable, Identifiable, Equatable {
    let articleHZID: String
    let articleHZTitle: String
    let articleHZPreview: String
    let articleHZSymbol: String
    let articleHZLink: String
    let articleHZPages: [ArticlePageHZContent]

    var id: String { articleHZID }

    enum CodingKeys: String, CodingKey {
        case articleHZID = "id"
        case articleHZTitle = "title"
        case articleHZPreview = "preview"
        case articleHZSymbol = "symbol"
        case articleHZLink = "link"
        case articleHZPages = "pages"
    }
}

struct TestAnswerHZContent: Codable, Sendable, Equatable {
    let testAnswerHZText: String
    let testAnswerHZScore: Int

    enum CodingKeys: String, CodingKey {
        case testAnswerHZText = "text"
        case testAnswerHZScore = "score"
    }
}

struct TestQuestionHZContent: Codable, Sendable, Equatable {
    let testQuestionHZText: String
    let testQuestionHZAnswers: [TestAnswerHZContent]

    enum CodingKeys: String, CodingKey {
        case testQuestionHZText = "text"
        case testQuestionHZAnswers = "answers"
    }
}

struct TestResultSectionHZContent: Codable, Sendable, Equatable {
    let testResultHZTitle: String
    let testResultHZDescription: String
    let testResultHZStart: Int
    let testResultHZEnd: Int
    let testResultHZSectionName: String

    enum CodingKeys: String, CodingKey {
        case testResultHZTitle = "title"
        case testResultHZDescription = "description"
        case testResultHZStart = "start"
        case testResultHZEnd = "end"
        case testResultHZSectionName = "section"
    }
}

struct TestHZContent: Codable, Sendable, Identifiable, Equatable {
    let testHZID: Int
    let testHZTitle: String
    let testHZGroup: String
    let testHZIcon: String
    let testHZSummary: String
    let testHZWarnings: String
    let testHZScale: [Int]
    let testHZCalculation: String
    let testHZResultProgressVisible: Bool
    let testHZQuestions: [TestQuestionHZContent]
    let testHZResults: [TestResultSectionHZContent]

    var id: Int { testHZID }

    enum CodingKeys: String, CodingKey {
        case testHZID = "id"
        case testHZTitle = "title"
        case testHZGroup = "group"
        case testHZIcon = "icon"
        case testHZSummary = "summary"
        case testHZWarnings = "warnings"
        case testHZScale = "scale"
        case testHZCalculation = "calculation"
        case testHZResultProgressVisible = "resultProgressVisible"
        case testHZQuestions = "questions"
        case testHZResults = "results"
    }
}

struct TestGroupHZContent: Codable, Sendable, Identifiable, Equatable {
    let testGroupHZID: String
    let testGroupHZTitle: String
    let testGroupHZSymbol: String
    let testGroupHZColor: [Double]
    let testGroupHZTestIDs: [Int]

    var id: String { testGroupHZID }

    enum CodingKeys: String, CodingKey {
        case testGroupHZID = "id"
        case testGroupHZTitle = "title"
        case testGroupHZSymbol = "symbol"
        case testGroupHZColor = "color"
        case testGroupHZTestIDs = "testIDs"
    }
}

struct RiskOptionHZContent: Codable, Sendable, Equatable {
    let riskOptionHZText: String
    let riskOptionHZScore: Int
    let riskOptionHZExtra: Int
    let riskOptionHZHint: String

    enum CodingKeys: String, CodingKey {
        case riskOptionHZText = "text"
        case riskOptionHZScore = "score"
        case riskOptionHZExtra = "extra"
        case riskOptionHZHint = "hint"
    }
}

struct RiskStepHZContent: Codable, Sendable, Equatable {
    let riskStepHZAction: String
    let riskStepHZTitle: String
    let riskStepHZQuestion: String
    let riskStepHZDetail: String
    let riskStepHZAllowsMultiple: Bool
    let riskStepHZOptions: [RiskOptionHZContent]
    let riskStepHZKnowledgeHint: String
    let riskStepHZDuration: Int
    let riskStepHZQuestionnaireID: Int

    enum CodingKeys: String, CodingKey {
        case riskStepHZAction = "action"
        case riskStepHZTitle = "title"
        case riskStepHZQuestion = "question"
        case riskStepHZDetail = "detail"
        case riskStepHZAllowsMultiple = "allowsMultiple"
        case riskStepHZOptions = "options"
        case riskStepHZKnowledgeHint = "knowledgeHint"
        case riskStepHZDuration = "duration"
        case riskStepHZQuestionnaireID = "questionnaireID"
    }
}

struct RiskLevelHZContent: Codable, Sendable, Equatable {
    let riskLevelHZTitle: String
    let riskLevelHZDescription: String
    let riskLevelHZStart: Int
    let riskLevelHZEnd: Int

    enum CodingKeys: String, CodingKey {
        case riskLevelHZTitle = "title"
        case riskLevelHZDescription = "description"
        case riskLevelHZStart = "start"
        case riskLevelHZEnd = "end"
    }
}

struct RiskTestHZContent: Codable, Sendable {
    let riskTestHZTitle: String
    let riskTestHZSteps: [RiskStepHZContent]
    let riskTestHZLevels: [RiskLevelHZContent]

    enum CodingKeys: String, CodingKey {
        case riskTestHZTitle = "title"
        case riskTestHZSteps = "steps"
        case riskTestHZLevels = "levels"
    }
}

struct HeartHealthTestHZContent: Codable, Sendable {
    let heartHealthTestHZTitle: String
    let heartHealthTestHZSteps: [RiskStepHZContent]

    enum CodingKeys: String, CodingKey {
        case heartHealthTestHZTitle = "title"
        case heartHealthTestHZSteps = "steps"
    }
}

struct TestCatalogHZContent: Codable, Sendable {
    let testCatalogHZGroups: [TestGroupHZContent]
    let testCatalogHZTests: [TestHZContent]
    let testCatalogHZRisk: RiskTestHZContent
    let testCatalogHZHeartHealth: HeartHealthTestHZContent

    enum CodingKeys: String, CodingKey {
        case testCatalogHZGroups = "groups"
        case testCatalogHZTests = "tests"
        case testCatalogHZRisk = "heartRisk"
        case testCatalogHZHeartHealth = "heartHealth"
    }
}

struct LoveDayHZContent: Codable, Sendable {
    let loveDayHZChallenges: [LoveChallengeTitleHZContent]

    enum CodingKeys: String, CodingKey {
        case loveDayHZChallenges = "challenges"
    }
}

struct LoveChallengeTitleHZContent: Codable, Sendable {
    let loveChallengeTitleHZText: String

    enum CodingKeys: String, CodingKey {
        case loveChallengeTitleHZText = "title"
    }
}

struct LoveChallengesHZContent: Codable, Sendable {
    let loveChallengesHZDys: [LoveDayHZContent]

    enum CodingKeys: String, CodingKey {
        case loveChallengesHZDys = "days"
    }
}

struct DietCategoryHZContent: Codable, Sendable, Identifiable {
    let dietCategoryHZID: String
    let dietCategoryHZTitle: String

    var id: String { dietCategoryHZID }

    enum CodingKeys: String, CodingKey {
        case dietCategoryHZID = "id"
        case dietCategoryHZTitle = "title"
    }
}

struct DietUnitHZContent: Codable, Sendable, Identifiable {
    let dietUnitHZID: String
    let dietUnitHZTitle: String
    let dietUnitHZMetric: Bool

    var id: String { dietUnitHZID }

    enum CodingKeys: String, CodingKey {
        case dietUnitHZID = "id"
        case dietUnitHZTitle = "title"
        case dietUnitHZMetric = "metric"
    }
}

struct DietRawIngredientHZContent: Codable, Sendable, Identifiable {
    let dietRawIngredientHZID: String
    let dietRawIngredientHZName: String
    let dietRawIngredientHZCategory: String
    let dietRawIngredientHZPurchaseUnit: String

    var id: String { dietRawIngredientHZID }

    enum CodingKeys: String, CodingKey {
        case dietRawIngredientHZID = "id"
        case dietRawIngredientHZName = "name"
        case dietRawIngredientHZCategory = "category"
        case dietRawIngredientHZPurchaseUnit = "purchaseUnit"
    }
}

struct RecipeIngredientHZContent: Codable, Sendable, Identifiable {
    let recipeIngredientHZID: String
    let recipeIngredientHZName: String
    let recipeIngredientHZQuantity: Double
    let recipeIngredientHZUnit: String
    let recipeIngredientHZPurchaseUnit: String
    let recipeIngredientHZCategory: String
    let recipeIngredientHZPreparation: String

    var id: String { recipeIngredientHZID }

    enum CodingKeys: String, CodingKey {
        case recipeIngredientHZID = "id"
        case recipeIngredientHZName = "name"
        case recipeIngredientHZQuantity = "quantity"
        case recipeIngredientHZUnit = "unit"
        case recipeIngredientHZPurchaseUnit = "purchaseUnit"
        case recipeIngredientHZCategory = "category"
        case recipeIngredientHZPreparation = "preparation"
    }
}

struct RecipeHZContent: Codable, Sendable, Identifiable {
    let recipeHZID: String
    let recipeHZName: String
    let recipeHZMealType: String
    let recipeHZDietID: String
    let recipeHZCalories: Int
    let recipeHZMinutes: Int
    let recipeHZServings: Double
    let recipeHZDescription: String
    let recipeHZSteps: [String]
    let recipeHZImageURL: String
    let recipeHZIngredients: [RecipeIngredientHZContent]
    let recipeHZCookware: [String]

    var id: String { recipeHZID }

    enum CodingKeys: String, CodingKey {
        case recipeHZID = "id"
        case recipeHZName = "name"
        case recipeHZMealType = "mealType"
        case recipeHZDietID = "dietID"
        case recipeHZCalories = "calories"
        case recipeHZMinutes = "minutes"
        case recipeHZServings = "servings"
        case recipeHZDescription = "description"
        case recipeHZSteps = "steps"
        case recipeHZImageURL = "imageURL"
        case recipeHZIngredients = "ingredients"
        case recipeHZCookware = "cookware"
    }
}

struct DietMealHZContent: Codable, Sendable, Identifiable {
    let dietMealHZID: String
    let dietMealHZRecipeID: String
    let dietMealHZMealType: String

    var id: String { dietMealHZID }

    enum CodingKeys: String, CodingKey {
        case dietMealHZID = "id"
        case dietMealHZRecipeID = "recipeID"
        case dietMealHZMealType = "mealType"
    }
}

struct DietDayHZContent: Codable, Sendable, Identifiable {
    let dietDayHZChallengeID: String
    let dietDayHZNumber: Int
    let dietDayHZMeals: [DietMealHZContent]

    var id: String { "\(dietDayHZChallengeID)-\(dietDayHZNumber)" }

    enum CodingKeys: String, CodingKey {
        case dietDayHZChallengeID = "challengeID"
        case dietDayHZNumber = "day"
        case dietDayHZMeals = "meals"
    }
}

struct DietMethodHZContent: Codable, Sendable, Identifiable {
    let dietMethodHZID: String
    let dietMethodHZTitle: String
    let dietMethodHZSummary: String

    var id: String { dietMethodHZID }

    enum CodingKeys: String, CodingKey {
        case dietMethodHZID = "id"
        case dietMethodHZTitle = "title"
        case dietMethodHZSummary = "summary"
    }
}

struct DietChallengeHZContent: Codable, Sendable, Identifiable {
    let dietChallengeHZID: String
    let dietChallengeHZDietID: String
    let dietChallengeHZTitle: String
    let dietChallengeHZDays: Int
    let dietChallengeHZSummary: String

    var id: String { dietChallengeHZID }

    enum CodingKeys: String, CodingKey {
        case dietChallengeHZID = "id"
        case dietChallengeHZDietID = "dietID"
        case dietChallengeHZTitle = "title"
        case dietChallengeHZDays = "days"
        case dietChallengeHZSummary = "summary"
    }
}

struct DietMealTypeHZContent: Codable, Sendable, Identifiable {
    let dietMealTypeHZID: String
    let dietMealTypeHZTitle: String
    let dietMealTypeHZSort: Int
    let dietMealTypeHZStartHour: Int

    var id: String { dietMealTypeHZID }

    enum CodingKeys: String, CodingKey {
        case dietMealTypeHZID = "id"
        case dietMealTypeHZTitle = "title"
        case dietMealTypeHZSort = "sort"
        case dietMealTypeHZStartHour = "startHour"
    }
}

struct DietCatalogHZContent: Codable, Sendable {
    let dietCatalogHZDietMethods: [DietMethodHZContent]
    let dietCatalogHZChallenges: [DietChallengeHZContent]
    let dietCatalogHZDays: [DietDayHZContent]
    let dietCatalogHZMealTypes: [DietMealTypeHZContent]
    let dietCatalogHZRecipes: [RecipeHZContent]
    let dietCatalogHZCategories: [DietCategoryHZContent]
    let dietCatalogHZUnits: [DietUnitHZContent]
    let dietCatalogHZRawIngredients: [DietRawIngredientHZContent]
    let dietCatalogHZCookware: [String]
    let dietCatalogHZPreparationStates: [String]

    enum CodingKeys: String, CodingKey {
        case dietCatalogHZDietMethods = "diets"
        case dietCatalogHZChallenges = "challenges"
        case dietCatalogHZDays = "days"
        case dietCatalogHZMealTypes = "mealTypes"
        case dietCatalogHZRecipes = "recipes"
        case dietCatalogHZCategories = "categories"
        case dietCatalogHZUnits = "units"
        case dietCatalogHZRawIngredients = "rawIngredients"
        case dietCatalogHZCookware = "cookware"
        case dietCatalogHZPreparationStates = "preparationStates"
    }
}

enum ContentHZRepository {
    static let contentHZVersion = 1

    static let gradingHZContent: GradeContentHZ = loadHZ("GradingTables", fallbackHZ: GradeContentHZ(tablesHZ: [:]))
    static let dailyAdviceHZ: [String] = loadHZ("DailyAdvice", fallbackHZ: [])
    static let heartFactsHZ: [String] = loadHZ("HeartFacts", fallbackHZ: [])
    static let articlesHZ: [ArticleHZContent] = loadHZ("Articles", fallbackHZ: [])
    static let testCatalogHZ: TestCatalogHZContent? = loadHZOptional("TestCatalog")
    static let loveChallengesHZ: LoveChallengesHZContent? = loadHZOptional("LoveChallenges")
    static let dietCatalogHZ: DietCatalogHZContent? = loadHZOptional("DietCatalog")

    static func loadHZ<T: Decodable>(_ nameHZValue: String, fallbackHZ: @autoclosure () -> T) -> T {
        guard let valueHZValue = loadHZOptional(nameHZValue, as: T.self) else {
            #if DEBUG
            print("[ContentHZ] 无法加载内容资源 \(nameHZValue).json，已使用回退值")
            #endif
            return fallbackHZ()
        }
        return valueHZValue
    }

    static func loadHZOptional<T: Decodable>(_ nameHZValue: String, as typeHZValue: T.Type = T.self) -> T? {
        guard let urlHZValue = Bundle.main.url(forResource: nameHZValue, withExtension: "json", subdirectory: "Content")
            ?? Bundle.main.url(forResource: nameHZValue, withExtension: "json") else {
            return nil
        }
        do {
            let dataHZValue = try Data(contentsOf: urlHZValue)
            return try JSONDecoder().decode(T.self, from: dataHZValue)
        } catch {
            #if DEBUG
            print("[ContentHZ] 解码失败 \(nameHZValue): \(error)")
            #endif
            return nil
        }
    }
}
