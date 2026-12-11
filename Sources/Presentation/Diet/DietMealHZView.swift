// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct DietDailyMenuHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue

    let challengeIDHZValue: String
    let dayHZValue: Int

    @State private var selectedRecipeHZValue: RecipeHZContent?
    @State private var showShoppingHZValue = false

    private var progressHZValue: DietChallengeProgressHZRecord? { storeHZValue.snapshotHZValue.dietProgressHZValue }
    private var isActiveHZValue: Bool { progressHZValue?.dietProgressHZChallengeID == challengeIDHZValue }
    private var dayHZContent: DietDayHZContent? { DietContentHZ.dayHZ(challengeIDHZValue: challengeIDHZValue, dayHZValue: dayHZValue) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("第 \(dayHZValue) 天")
                            .font(.hzTitle)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text(DietContentHZ.challengeHZ(challengeIDHZValue)?.dietChallengeHZTitle ?? "")
                            .font(.hzFootnote)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                    Spacer()
                    Button {
                        showShoppingHZValue = true
                    } label: {
                        Label("购物清单", systemImage: "cart.fill")
                            .font(.hzCaption.weight(.semibold))
                    }
                    .buttonStyle(HZCompactButtonStyle())
                }
                if let dayHZContent {
                    ForEach(dayHZContent.dietDayHZMeals) { mealHZValue in
                        mealCardHZ(mealHZValue)
                    }
                }
                if !isActiveHZValue {
                    Text("开始挑战后即可记录打卡与购物清单。")
                        .font(.hzCaption)
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
            }
            .padding(18)
            .padding(.bottom, 24)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("每日餐单")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedRecipeHZValue) { recipeHZValue in
            NavigationStack { RecipeDetailHZView(recipeHZValue: recipeHZValue) }
        }
        .sheet(isPresented: $showShoppingHZValue) {
            NavigationStack { DietShoppingListHZView(challengeIDHZValue: challengeIDHZValue, dayHZValue: dayHZValue) }
        }
        .accessibilityIdentifier("dietDailyMenuScreen")
    }

    private func mealCardHZ(_ mealHZValue: DietMealHZContent) -> some View {
        let recipeHZValue = DietContentHZ.recipeHZ(mealHZValue.dietMealHZRecipeID)
        let isCheckedHZValue = progressHZValue?.dietProgressHZCheckedMealIDs.contains(mealHZValue.dietMealHZID) ?? false
        let isFavoriteHZValue = progressHZValue?.dietProgressHZFavoriteMealIDs.contains(mealHZValue.dietMealHZID) ?? false
        return HZCardHZ(paddingHZValue: 0) {
            VStack(alignment: .leading, spacing: 0) {
                recipePlaceholderHZ(recipeHZValue: recipeHZValue, heightHZValue: 110)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        HZBadgeHZ(textHZValue: DietContentHZ.mealTypeTitleHZ(mealHZValue.dietMealHZMealType), colorHZValue: HZTheme.accentHZGreen)
                        Spacer()
                        Button {
                            toggleFavoriteHZ(mealHZValue)
                        } label: {
                            Image(systemName: isFavoriteHZValue ? "heart.fill" : "heart")
                                .foregroundStyle(isFavoriteHZValue ? HZTheme.heartHZRed : HZTheme.tertiaryHZText)
                        }
                        .buttonStyle(.plain)
                        .disabled(!isActiveHZValue)
                    }
                    Text(recipeHZValue?.recipeHZName ?? "未知餐点")
                        .font(.hzHeadline)
                        .foregroundStyle(HZTheme.primaryHZText)
                    HStack(spacing: 12) {
                        Label("\(recipeHZValue?.recipeHZCalories ?? 0) 千卡", systemImage: "flame.fill")
                        Label("\(recipeHZValue?.recipeHZMinutes ?? 0) 分钟", systemImage: "clock")
                        Label(servingsTextHZ(recipeHZValue?.recipeHZServings ?? 1), systemImage: "person.2.fill")
                    }
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    HStack(spacing: 10) {
                        Button {
                            selectedRecipeHZValue = recipeHZValue
                        } label: {
                            Text("查看食谱")
                                .font(.hzCaption.weight(.semibold))
                                .foregroundStyle(HZTheme.accentHZRed)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                        Button {
                            toggleCheckedHZ(mealHZValue, recipeHZValue: recipeHZValue)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: isCheckedHZValue ? "checkmark.circle.fill" : "circle")
                                Text(isCheckedHZValue ? "已吃" : "吃了")
                            }
                            .font(.hzCaption.weight(.semibold))
                            .foregroundStyle(isCheckedHZValue ? .white : HZTheme.accentHZGreen)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(isCheckedHZValue ? HZTheme.accentHZGreen : HZTheme.accentHZGreen.opacity(0.12))
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(!isActiveHZValue)
                    }
                }
                .padding(14)
            }
        }
    }

    private func recipePlaceholderHZ(recipeHZValue: RecipeHZContent?, heightHZValue: CGFloat) -> some View {
        ZStack {
            LinearGradient(
                colors: [HZTheme.accentHZGreen.opacity(0.5), HZTheme.accentHZBlue.opacity(0.4)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            Image(systemName: "fork.knife")
                .font(.system(size: 30))
                .foregroundStyle(.white.opacity(0.9))
        }
        .frame(height: heightHZValue)
        .clipped()
    }

    private func servingsTextHZ(_ servingsHZValue: Double) -> String {
        if servingsHZValue == floor(servingsHZValue) { return "\(Int(servingsHZValue)) 份" }
        return String(format: "%.1f 份", servingsHZValue)
    }

    private func toggleCheckedHZ(_ mealHZValue: DietMealHZContent, recipeHZValue: RecipeHZContent?) {
        guard var progressHZValue, progressHZValue.dietProgressHZChallengeID == challengeIDHZValue else { return }
        let wasCheckedHZValue = progressHZValue.dietProgressHZCheckedMealIDs.contains(mealHZValue.dietMealHZID)
        if wasCheckedHZValue {
            progressHZValue.dietProgressHZCheckedMealIDs.remove(mealHZValue.dietMealHZID)
        } else {
            progressHZValue.dietProgressHZCheckedMealIDs.insert(mealHZValue.dietMealHZID)
        }
        let dayCountHZValue = DietContentHZ.challengeHZ(challengeIDHZValue)?.dietChallengeHZDays ?? 7
        progressHZValue.dietProgressHZCompleted = progressHZValue.dietProgressHZCheckedMealIDs.count >= dayCountHZValue * 3
        DietEventHZ.logMealHZ(
            eventIDHZ: wasCheckedHZValue ? 8 : 7,
            mealIDHZValue: mealHZValue.dietMealHZID,
            mealNameHZValue: recipeHZValue?.recipeHZName ?? "",
            caloriesHZValue: recipeHZValue?.recipeHZCalories ?? 0,
            dayHZValue: dayHZValue
        )
        let updatedHZValue = progressHZValue
        Task { await storeHZValue.applyQuietlyHZ(.updateDietHZProgress(updatedHZValue)) }
    }

    private func toggleFavoriteHZ(_ mealHZValue: DietMealHZContent) {
        guard var progressHZValue, progressHZValue.dietProgressHZChallengeID == challengeIDHZValue else { return }
        if progressHZValue.dietProgressHZFavoriteMealIDs.contains(mealHZValue.dietMealHZID) {
            progressHZValue.dietProgressHZFavoriteMealIDs.remove(mealHZValue.dietMealHZID)
        } else {
            progressHZValue.dietProgressHZFavoriteMealIDs.insert(mealHZValue.dietMealHZID)
        }
        let updatedHZValue = progressHZValue
        Task { await storeHZValue.applyQuietlyHZ(.updateDietHZProgress(updatedHZValue)) }
    }
}

enum DietEventHZ {
    static func logMealHZ(eventIDHZ: Int, mealIDHZValue: String, mealNameHZValue: String, caloriesHZValue: Int, dayHZValue: Int) {
        #if DEBUG
        print("[DietHZ] event \(eventIDHZ): \(mealNameHZValue) \(caloriesHZValue) kcal day \(dayHZValue)")
        #endif
        _ = mealIDHZValue
    }
}

struct RecipeDetailHZView: View {
    @Environment(\.dismiss) private var dismissHZValue
    let recipeHZValue: RecipeHZContent

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ZStack {
                    LinearGradient(colors: [HZTheme.accentHZGreen.opacity(0.55), HZTheme.accentHZBlue.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image(systemName: "fork.knife")
                        .font(.system(size: 50))
                        .foregroundStyle(.white)
                }
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                Text(recipeHZValue.recipeHZName)
                    .font(.hzTitle)
                    .foregroundStyle(HZTheme.primaryHZText)
                Text(recipeHZValue.recipeHZDescription)
                    .font(.hzBody)
                    .foregroundStyle(HZTheme.secondaryHZText)
                HStack(spacing: 16) {
                    Label("\(recipeHZValue.recipeHZCalories) 千卡", systemImage: "flame.fill")
                    Label("\(recipeHZValue.recipeHZMinutes) 分钟", systemImage: "clock")
                    Label("\(recipeHZValue.recipeHZIngredients.count) 种配料", systemImage: "list.bullet")
                }
                .font(.hzFootnote)
                .foregroundStyle(HZTheme.secondaryHZText)
                HZCardHZ {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("配料")
                            .font(.hzHeadline)
                            .foregroundStyle(HZTheme.primaryHZText)
                        ForEach(recipeHZValue.recipeHZIngredients) { ingredientHZValue in
                            HStack {
                                Text(ingredientHZValue.recipeIngredientHZName + " " + ingredientHZValue.recipeIngredientHZPreparation)
                                    .font(.hzSubheadline)
                                    .foregroundStyle(HZTheme.primaryHZText)
                                Spacer()
                                Text(DietContentHZ.displayQuantityHZ(
                                    quantityHZValue: ingredientHZValue.recipeIngredientHZQuantity,
                                    unitHZValue: ingredientHZValue.recipeIngredientHZUnit,
                                    usesMetricHZValue: storeUsesMetricHZ
                                ))
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.secondaryHZText)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
                HZCardHZ {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("做法")
                            .font(.hzHeadline)
                            .foregroundStyle(HZTheme.primaryHZText)
                        ForEach(Array(recipeHZValue.recipeHZSteps.enumerated()), id: \.offset) { pairHZValue in
                            HStack(alignment: .top, spacing: 8) {
                                Text("\(pairHZValue.offset + 1)")
                                    .font(.hzCaption.weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 20, height: 20)
                                    .background(HZTheme.accentHZGreen)
                                    .clipShape(Circle())
                                Text(pairHZValue.element)
                                    .font(.hzSubheadline)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
            }
            .padding(18)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("食谱")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("关闭") { dismissHZValue() }
            }
        }
    }

    @EnvironmentObject private var storeHZValue: AppHZStore
    private var storeUsesMetricHZ: Bool { storeHZValue.profileHZValue.profileHUsesMetric }
}

struct DietShoppingListHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue

    let challengeIDHZValue: String
    let dayHZValue: Int

    @State private var shareItemsHZValue: [Any] = []
    @State private var showShareHZValue = false

    private var progressHZValue: DietChallengeProgressHZRecord? { storeHZValue.snapshotHZValue.dietProgressHZValue }
    private var usesMetricHZValue: Bool { storeHZValue.profileHZValue.profileHUsesMetric }
    private var groceryKeyHZValue: String { "\(challengeIDHZValue)-\(dayHZValue)" }

    private var checkedIDsHZValue: Set<String> {
        progressHZValue?.dietProgressHZGroceryChecked[groceryKeyHZValue] ?? []
    }

    private var itemsHZValue: [ShoppingItemHZ] {
        guard let dayHZValue = DietContentHZ.dayHZ(challengeIDHZValue: challengeIDHZValue, dayHZValue: dayHZValue) else { return [] }
        var groupedHZValue: [String: (titleHZValue: String, categoryHZValue: String, quantityHZValue: Double, unitHZValue: String)] = [:]
        var cookwareHZValue = Set<String>()
        for mealHZValue in dayHZValue.dietDayHZMeals {
            guard let recipeHZValue = DietContentHZ.recipeHZ(mealHZValue.dietMealHZRecipeID) else { continue }
            for ingredientHZValue in recipeHZValue.recipeHZIngredients {
                guard let factorHZValue = DietContentHZ.conversionFactorHZ(
                    fromHZValue: ingredientHZValue.recipeIngredientHZUnit,
                    toHZValue: ingredientHZValue.recipeIngredientHZPurchaseUnit
                ) else { continue }
                let keyHZValue = "\(ingredientHZValue.recipeIngredientHZName)|\(ingredientHZValue.recipeIngredientHZCategory)|\(ingredientHZValue.recipeIngredientHZPurchaseUnit)"
                let convertedQuantityHZValue = ingredientHZValue.recipeIngredientHZQuantity * factorHZValue
                let previousHZValue = groupedHZValue[keyHZValue]
                groupedHZValue[keyHZValue] = (
                    titleHZValue: ingredientHZValue.recipeIngredientHZName + " " + ingredientHZValue.recipeIngredientHZPreparation,
                    categoryHZValue: ingredientHZValue.recipeIngredientHZCategory,
                    quantityHZValue: (previousHZValue?.quantityHZValue ?? 0) + convertedQuantityHZValue,
                    unitHZValue: ingredientHZValue.recipeIngredientHZPurchaseUnit
                )
            }
            for cookwareHZItem in recipeHZValue.recipeHZCookware {
                cookwareHZValue.insert(cookwareHZItem)
            }
        }
        var itemsHZValue = groupedHZValue.map { keyHZValue, valueHZValue in
            ShoppingItemHZ(
                idHZValue: keyHZValue,
                titleHZValue: "\(valueHZValue.titleHZValue)  \(DietContentHZ.displayQuantityHZ(quantityHZValue: valueHZValue.quantityHZValue, unitHZValue: valueHZValue.unitHZValue, usesMetricHZValue: usesMetricHZValue))",
                categoryIDHZValue: valueHZValue.categoryHZValue,
                checkedHZValue: checkedIDsHZValue.contains(keyHZValue),
                isCookwareHZValue: false
            )
        }
        itemsHZValue.sort {
            if $0.categoryIDHZValue == $1.categoryIDHZValue { return $0.titleHZValue < $1.titleHZValue }
            return DietContentHZ.categoryOrderHZ($0.categoryIDHZValue) < DietContentHZ.categoryOrderHZ($1.categoryIDHZValue)
        }
        for cookwareHZItem in cookwareHZValue.sorted() {
            let keyHZValue = "cookware|\(cookwareHZItem)"
            itemsHZValue.append(ShoppingItemHZ(idHZValue: keyHZValue, titleHZValue: cookwareHZItem, categoryIDHZValue: "other", checkedHZValue: checkedIDsHZValue.contains(keyHZValue), isCookwareHZValue: true))
        }
        if itemsHZValue.isEmpty {
            itemsHZValue.append(ShoppingItemHZ(idHZValue: "other-empty", titleHZValue: "今日无需采购", categoryIDHZValue: "other", checkedHZValue: false, isCookwareHZValue: false))
        }
        return itemsHZValue
    }

    private var groupedCategoriesHZValue: [(String, [ShoppingItemHZ])] {
        let groupedHZValue = Dictionary(grouping: itemsHZValue) { $0.categoryIDHZValue }
        return groupedHZValue.keys.sorted { lhsHZValue, rhsHZValue in
            DietContentHZ.categoryOrderHZ(lhsHZValue) < DietContentHZ.categoryOrderHZ(rhsHZValue)
        }.map { keyHZValue in
            (DietContentHZ.categoryTitleHZ(keyHZValue), groupedHZValue[keyHZValue] ?? [])
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("第 \(dayHZValue) 天购物清单")
                            .font(.hzTitle3)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text(DietContentHZ.challengeHZ(challengeIDHZValue)?.dietChallengeHZTitle ?? "")
                            .font(.hzFootnote)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                    Spacer()
                    Button {
                        shareHZ()
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundStyle(HZTheme.accentHZRed)
                    }
                }
                if itemsHZValue.isEmpty {
                    HZEmptyStateHZ(
                        symbolHZValue: "cart",
                        titleHZValue: "清单为空",
                        messageHZValue: "Choose a day to see your shopping list."
                    )
                } else {
                    ForEach(groupedCategoriesHZValue, id: \.0) { categoryHZValue in
                        VStack(alignment: .leading, spacing: 7) {
                            Text(categoryHZValue.0)
                                .font(.hzSubheadline.weight(.semibold))
                                .foregroundStyle(HZTheme.primaryHZText)
                            ForEach(categoryHZValue.1) { itemHZValue in
                                Button {
                                    toggleItemHZ(itemHZValue)
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: itemHZValue.checkedHZValue ? "checkmark.circle.fill" : "circle")
                                            .font(.system(size: 20))
                                            .foregroundStyle(itemHZValue.checkedHZValue ? HZTheme.accentHZGreen : HZTheme.secondaryHZSurface)
                                        Text(itemHZValue.titleHZValue)
                                            .font(.hzSubheadline)
                                            .foregroundStyle(itemHZValue.checkedHZValue ? HZTheme.secondaryHZText : HZTheme.primaryHZText)
                                            .strikethrough(itemHZValue.checkedHZValue)
                                        Spacer()
                                    }
                                    .padding(.vertical, 7)
                                }
                                .buttonStyle(.plain)
                                .disabled(progressHZValue == nil)
                            }
                        }
                        .padding(13)
                        .background(HZTheme.cardHZBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                    }
                    Button("清空已买标记") {
                        clearCheckedHZ()
                    }
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.secondaryHZText)
                }
                Text("清单按配料与商品分类聚合；购物清单按采购计量展示，并根据你的单位制换算。器具单独列在“其他”。")
                    .font(.hzCaption2)
                    .foregroundStyle(HZTheme.tertiaryHZText)
            }
            .padding(18)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("购物清单")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("关闭") { dismissHZValue() }
            }
        }
        .sheet(isPresented: $showShareHZValue) {
            HZShareSheetHZ(itemsHZValue: shareItemsHZValue)
        }
        .accessibilityIdentifier("shoppingListScreen")
    }

    private func toggleItemHZ(_ itemHZValue: ShoppingItemHZ) {
        guard var progressHZValue else { return }
        var checkedHZValue = progressHZValue.dietProgressHZGroceryChecked[groceryKeyHZValue] ?? []
        if checkedHZValue.contains(itemHZValue.idHZValue) {
            checkedHZValue.remove(itemHZValue.idHZValue)
        } else {
            checkedHZValue.insert(itemHZValue.idHZValue)
        }
        progressHZValue.dietProgressHZGroceryChecked[groceryKeyHZValue] = checkedHZValue
        let updatedHZValue = progressHZValue
        Task { await storeHZValue.applyQuietlyHZ(.updateDietHZProgress(updatedHZValue)) }
    }

    private func clearCheckedHZ() {
        guard var progressHZValue else { return }
        progressHZValue.dietProgressHZGroceryChecked[groceryKeyHZValue] = []
        let updatedHZValue = progressHZValue
        Task { await storeHZValue.applyQuietlyHZ(.updateDietHZProgress(updatedHZValue)) }
    }

    private func shareHZ() {
        let remainingHZValue = itemsHZValue.filter { !$0.checkedHZValue }.map(\.titleHZValue)
        let titleHZValue = "第 \(dayHZValue) 天 · 我的 \(DietContentHZ.challengeHZ(challengeIDHZValue)?.dietChallengeHZTitle ?? "饮食") 挑战！"
        let bodyHZValue = "以下是我还需要购买的食材：\n" + remainingHZValue.joined(separator: "\n")
        shareItemsHZValue = [titleHZValue, bodyHZValue]
        showShareHZValue = true
    }
}
