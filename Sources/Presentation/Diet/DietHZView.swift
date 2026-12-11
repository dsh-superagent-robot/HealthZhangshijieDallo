// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

enum DietContentHZ {
    static var catalogHZ: DietCatalogHZContent? { ContentHZRepository.dietCatalogHZ }

    static func challengeHZ(_ idHZValue: String) -> DietChallengeHZContent? {
        catalogHZ?.dietCatalogHZChallenges.first { $0.dietChallengeHZID == idHZValue }
    }

    static func methodHZ(_ idHZValue: String) -> DietMethodHZContent? {
        catalogHZ?.dietCatalogHZDietMethods.first { $0.dietMethodHZID == idHZValue }
    }

    static func daysHZ(challengeIDHZValue: String) -> [DietDayHZContent] {
        catalogHZ?.dietCatalogHZDays.filter { $0.dietDayHZChallengeID == challengeIDHZValue }.sorted { $0.dietDayHZNumber < $1.dietDayHZNumber } ?? []
    }

    static func dayHZ(challengeIDHZValue: String, dayHZValue: Int) -> DietDayHZContent? {
        daysHZ(challengeIDHZValue: challengeIDHZValue).first { $0.dietDayHZNumber == dayHZValue }
    }

    static func recipeHZ(_ idHZValue: String) -> RecipeHZContent? {
        catalogHZ?.dietCatalogHZRecipes.first { $0.recipeHZID == idHZValue }
    }

    static func mealTypeTitleHZ(_ idHZValue: String) -> String {
        catalogHZ?.dietCatalogHZMealTypes.first { $0.dietMealTypeHZID == idHZValue }?.dietMealTypeHZTitle ?? idHZValue
    }

    static func categoryTitleHZ(_ idHZValue: String) -> String {
        catalogHZ?.dietCatalogHZCategories.first { $0.dietCategoryHZID == idHZValue }?.dietCategoryHZTitle ?? "其他"
    }

    static func categoryOrderHZ(_ idHZValue: String) -> Int {
        catalogHZ?.dietCatalogHZCategories.firstIndex { $0.dietCategoryHZID == idHZValue } ?? 99
    }

    static func conversionFactorHZ(fromHZValue: String, toHZValue: String) -> Double? {
        if fromHZValue == toHZValue { return 1 }
        let weightHZ: [String: Double] = ["gram": 1, "kilogram": 1000, "ounce": 28.3495, "pound": 453.592]
        let volumeHZ: [String: Double] = ["milliliter": 1, "liter": 1000, "tablespoon": 14.7868, "teaspoon": 4.92892, "cup": 236.588, "fluid_ounce": 29.5735]
        let countHZ: Set<String> = ["piece", "slice", "clove", "bunch", "can", "strip", "stalk", "sprig", "grain", "bag", "box", "pinch", "handful", "package", "glass", "block"]
        if let fromWeightHZ = weightHZ[fromHZValue], let toWeightHZ = weightHZ[toHZValue] {
            return fromWeightHZ / toWeightHZ
        }
        if let fromVolumeHZ = volumeHZ[fromHZValue], let toVolumeHZ = volumeHZ[toHZValue] {
            return fromVolumeHZ / toVolumeHZ
        }
        if countHZ.contains(fromHZValue), countHZ.contains(toHZValue) {
            return 1
        }
        return nil
    }

    static func displayQuantityHZ(quantityHZValue: Double, unitHZValue: String, usesMetricHZValue: Bool) -> String {
        var quantityHZ = quantityHZValue
        var unitHZ = unitHZValue
        if !usesMetricHZValue {
            switch unitHZValue {
            case "gram": quantityHZ *= 0.035274; unitHZ = "ounce"
            case "kilogram": quantityHZ *= 2.2046226; unitHZ = "pound"
            case "milliliter": quantityHZ *= 0.033814; unitHZ = "fluid_ounce"
            case "liter": quantityHZ *= 4.22675; unitHZ = "cup"
            default: break
            }
        }
        let unitTitleHZ = catalogHZ?.dietCatalogHZUnits.first { $0.dietUnitHZID == unitHZ }?.dietUnitHZTitle ?? unitHZ
        let roundedHZValue = quantityHZ >= 10 ? String(format: "%.0f", quantityHZ) : String(format: "%.1f", quantityHZ)
        return "\(roundedHZValue) \(unitTitleHZ)"
    }
}

struct ShoppingItemHZ: Identifiable {
    let idHZValue: String
    let titleHZValue: String
    let categoryIDHZValue: String
    var checkedHZValue: Bool
    let isCookwareHZValue: Bool

    var id: String { idHZValue }
}

struct DietHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var paywallHZValue: PaywallHZCoordinator

    private var progressHZValue: DietChallengeProgressHZRecord? { storeHZValue.snapshotHZValue.dietProgressHZValue }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                heroHZ
                if let progressHZValue, let challengeHZValue = DietContentHZ.challengeHZ(progressHZValue.dietProgressHZChallengeID) {
                    activeChallengeCardHZ(challengeHZValue: challengeHZValue, progressHZValue: progressHZValue)
                }
                challengeListHZ
                Text("所有饮食内容随应用提供，热量与营养数值为参考值。")
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.tertiaryHZText)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 26)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("营养")
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("dietScreen")
    }

    private var heroHZ: some View {
        ZStack(alignment: .leading) {
            LinearGradient(colors: [HZTheme.accentHZGreen.opacity(0.9), HZTheme.accentHZBlue.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("吃得更好，\n每天都更有能量")
                        .font(.system(size: 25, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("7 种饮食法 · 9 个挑战 · 21 份食谱")
                        .font(.hzFootnote)
                        .foregroundStyle(.white.opacity(0.85))
                }
                Spacer()
                Image(systemName: "carrot.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(20)
        }
        .frame(height: 150)
        .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
    }

    private func activeChallengeCardHZ(challengeHZValue: DietChallengeHZContent, progressHZValue: DietChallengeProgressHZRecord) -> some View {
        NavigationLink {
            DietChallengeHZView(challengeIDHZValue: challengeHZValue.dietChallengeHZID)
        } label: {
            HZCardHZ {
                HStack(spacing: 12) {
                    ZStack {
                        Circle().fill(HZTheme.accentHZGreen.opacity(0.18)).frame(width: 48, height: 48)
                        Image(systemName: "fork.knife")
                            .foregroundStyle(HZTheme.accentHZGreen)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("正在进行")
                            .font(.hzCaption)
                            .foregroundStyle(HZTheme.secondaryHZText)
                        Text(challengeHZValue.dietChallengeHZTitle)
                            .font(.hzHeadline)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text("已打卡 \(progressHZValue.dietProgressHZCheckedMealIDs.count) 餐")
                            .font(.hzCaption)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(HZTheme.tertiaryHZText)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var challengeListHZ: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("选择饮食挑战")
                .font(.hzTitle3)
                .foregroundStyle(HZTheme.primaryHZText)
            ForEach(ContentHZRepository.dietCatalogHZ?.dietCatalogHZChallenges ?? []) { challengeHZValue in
                let isPremiumHZValue = challengeHZValue.dietChallengeHZDays > 7
                NavigationLink {
                    DietChallengeHZView(challengeIDHZValue: challengeHZValue.dietChallengeHZID)
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(HZTheme.accentHZGreen.opacity(0.14))
                                .frame(width: 48, height: 48)
                            Image(systemName: "leaf.fill")
                                .foregroundStyle(HZTheme.accentHZGreen)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(challengeHZValue.dietChallengeHZTitle)
                                    .font(.hzHeadline)
                                    .foregroundStyle(HZTheme.primaryHZText)
                                if isPremiumHZValue {
                                    HZBadgeHZ(textHZValue: "高级版", colorHZValue: HZTheme.accentHZOrange)
                                }
                            }
                            Text("\(DietContentHZ.methodHZ(challengeHZValue.dietChallengeHZDietID)?.dietMethodHZTitle ?? "") · \(challengeHZValue.dietChallengeHZDays) 天")
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.secondaryHZText)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(HZTheme.tertiaryHZText)
                    }
                    .padding(12)
                    .background(HZTheme.cardHZBackground)
                    .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("dietChallenge_\(challengeHZValue.dietChallengeHZID)")
                .simultaneousGesture(TapGesture().onEnded {
                    if isPremiumHZValue && !storeHZValue.isPremiumHZValue {
                        paywallHZValue.presentHZ(.dietHZPosition)
                    }
                })
            }
        }
    }
}

struct DietChallengeHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var paywallHZValue: PaywallHZCoordinator
    @Environment(\.dismiss) private var dismissHZValue

    let challengeIDHZValue: String

    @State private var showDailyHZValue = false
    @State private var dailyDayHZValue = 1
    @State private var showShoppingHZValue = false
    @State private var shoppingDayHZValue = 1
    @State private var showStartConfirmHZValue = false
    @State private var conflictChallengeHZValue: DietChallengeHZContent?
    @State private var conflictTargetIDHZValue: String?
    @State private var showConflictChallengeHZValue = false
    @State private var showRestartConfirmHZValue = false

    private var challengeHZValue: DietChallengeHZContent? { DietContentHZ.challengeHZ(challengeIDHZValue) }
    private var progressHZValue: DietChallengeProgressHZRecord? { storeHZValue.snapshotHZValue.dietProgressHZValue }
    private var isThisActiveHZValue: Bool { progressHZValue?.dietProgressHZChallengeID == challengeIDHZValue }
    private var daysHZValue: [DietDayHZContent] { DietContentHZ.daysHZ(challengeIDHZValue: challengeIDHZValue) }

    private var isCompletedHZValue: Bool {
        guard isThisActiveHZValue, let progressHZValue, let challengeHZValue else { return false }
        return progressHZValue.dietProgressHZCheckedMealIDs.count >= challengeHZValue.dietChallengeHZDays * 3
    }

    var body: some View {
        challengeBodyHZ
            .background(HZTheme.pageHZBackground.ignoresSafeArea())
            .navigationTitle(challengeHZValue?.dietChallengeHZTitle ?? "饮食挑战")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                bottomStartBarHZ
            }
            .navigationDestination(isPresented: $showDailyHZValue) {
                DietDailyMenuHZView(challengeIDHZValue: challengeIDHZValue, dayHZValue: dailyDayHZValue)
            }
            .navigationDestination(isPresented: $showShoppingHZValue) {
                DietShoppingListHZView(challengeIDHZValue: challengeIDHZValue, dayHZValue: shoppingDayHZValue)
            }
            .navigationDestination(isPresented: $showConflictChallengeHZValue) {
                if let conflictTargetIDHZValue {
                    DietChallengeHZView(challengeIDHZValue: conflictTargetIDHZValue)
                }
            }
            .confirmationDialog("开始挑战？", isPresented: $showStartConfirmHZValue, titleVisibility: .visible) {
                Button("开始") { reallyStartHZ() }
                Button("取消", role: .cancel) {}
            } message: {
                Text("第一顿早餐将在明天。请先浏览全部天数，并带上购物清单。")
            }
            .confirmationDialog("重启挑战？", isPresented: $showRestartConfirmHZValue, titleVisibility: .visible) {
                Button("重启", role: .destructive) { reallyStartHZ() }
                Button("取消", role: .cancel) {}
            } message: {
                Text("重启会丢弃当前挑战的全部进度，并从购物日重新开始。")
            }
            .alert("已有正在进行的挑战", isPresented: Binding(
                get: { conflictChallengeHZValue != nil },
                set: { if !$0 { conflictChallengeHZValue = nil } }
            )) {
                Button("前往挑战") {
                    if let conflictChallengeHZValue {
                        conflictTargetIDHZValue = conflictChallengeHZValue.dietChallengeHZID
                        self.conflictChallengeHZValue = nil
                        showConflictChallengeHZValue = true
                    }
                }
                Button("取消", role: .cancel) { conflictChallengeHZValue = nil }
            } message: {
                Text("Finish your \(conflictChallengeHZValue?.dietChallengeHZTitle ?? "") challenge first!")
            }
            .accessibilityIdentifier("dietChallengeScreen")
    }

    @ViewBuilder
    private var challengeBodyHZ: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let challengeHZValue {
                    headerHZ(challengeHZValue)
                    if isCompletedHZValue {
                        completionCardHZ(challengeHZValue)
                    } else if isThisActiveHZValue {
                        activeDaysHZ(challengeHZValue)
                    } else {
                        previewDaysHZ(challengeHZValue)
                    }
                } else {
                    Text("饮食内容加载失败")
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 110)
        }
    }

    @ViewBuilder
    private var bottomStartBarHZ: some View {
        if challengeHZValue != nil, !isThisActiveHZValue {
            Button {
                if let challengeHZValue {
                    startChallengeHZ(challengeHZValue)
                }
            } label: {
                Text("开始挑战")
            }
            .buttonStyle(HZPrimaryButtonStyle())
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 8)
            .background(HZTheme.pageHZBackground.opacity(0.98).ignoresSafeArea(edges: .bottom))
        }
    }

    private var dayCountHZ: Int { challengeHZValue?.dietChallengeHZDays ?? 7 }

    private func headerHZ(_ challengeHZValue: DietChallengeHZContent) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(LinearGradient(colors: [HZTheme.accentHZGreen.opacity(0.28), HZTheme.accentHZBlue.opacity(0.22)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(height: 200)
                Image(systemName: "fork.knife.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(HZTheme.accentHZGreen)
            }
            Text(challengeHZValue.dietChallengeHZTitle)
                .font(.hzTitle)
                .foregroundStyle(HZTheme.primaryHZText)
            Text(challengeHZValue.dietChallengeHZSummary)
                .font(.hzBody)
                .foregroundStyle(HZTheme.secondaryHZText)
            if let methodHZValue = DietContentHZ.methodHZ(challengeHZValue.dietChallengeHZDietID) {
                Text(methodHZValue.dietMethodHZSummary)
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
    }

    private func completionCardHZ(_ challengeHZValue: DietChallengeHZContent) -> some View {
        VStack(spacing: 14) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 60))
                .foregroundStyle(HZTheme.accentHZGreen)
            Text("恭喜！")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(HZTheme.primaryHZText)
            Text("\(challengeHZValue.dietChallengeHZTitle) 已完成。你已经建立了更健康的饮食习惯。")
                .font(.hzBody)
                .foregroundStyle(HZTheme.secondaryHZText)
                .multilineTextAlignment(.center)
            Button("重新开始") { showRestartConfirmHZValue = true }
                .buttonStyle(HZPrimaryButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(HZTheme.cardHZBackground)
        .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
    }

    private func activeDaysHZ(_ challengeHZValue: DietChallengeHZContent) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            shoppingDayCardHZ
            HStack {
                Text("每日餐单")
                    .font(.hzTitle3)
                    .foregroundStyle(HZTheme.primaryHZText)
                Spacer()
                Text("已打卡 \(progressHZValue?.dietProgressHZCheckedMealIDs.count ?? 0) 餐")
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
            ForEach(daysHZValue) { dayHZValue in
                Button {
                    dailyDayHZValue = dayHZValue.dietDayHZNumber
                    showDailyHZValue = true
                } label: {
                    dayRowHZ(dayHZValue, interactiveHZValue: true)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func previewDaysHZ(_ challengeHZValue: DietChallengeHZContent) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            shoppingDayCardHZ
            Text("挑战安排")
                .font(.hzTitle3)
                .foregroundStyle(HZTheme.primaryHZText)
            ForEach(daysHZValue) { dayHZValue in
                dayRowHZ(dayHZValue, interactiveHZValue: true)
                    .onTapGesture {
                        dailyDayHZValue = dayHZValue.dietDayHZNumber
                        showDailyHZValue = true
                    }
            }
        }
    }

    private var shoppingDayCardHZ: some View {
        Button {
            shoppingDayHZValue = 1
            showShoppingHZValue = true
        } label: {
            HZCardHZ {
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Label("购物日", systemImage: "cart.fill")
                            .font(.hzHeadline)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(HZTheme.tertiaryHZText)
                    }
                    Text("备好食材：先浏览全部天数，带上购物清单采购。点击开始后，第一顿早餐在明天。")
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.secondaryHZText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("shoppingDayCard")
    }

    private func dayRowHZ(_ dayHZValue: DietDayHZContent, interactiveHZValue: Bool) -> some View {
        let mealsHZValue = dayHZValue.dietDayHZMeals
        return HZCardHZ(paddingHZValue: 13) {
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text("第 \(dayHZValue.dietDayHZNumber) 天")
                        .font(.hzSubheadline.weight(.semibold))
                        .foregroundStyle(HZTheme.primaryHZText)
                    Spacer()
                    if isThisActiveHZValue {
                        let checkedHZValue = mealsHZValue.filter { progressHZValue?.dietProgressHZCheckedMealIDs.contains($0.dietMealHZID) ?? false }.count
                        Text("\(checkedHZValue)/3")
                            .font(.hzCaption.weight(.semibold))
                            .foregroundStyle(checkedHZValue == 3 ? HZTheme.accentHZGreen : HZTheme.secondaryHZText)
                    }
                    Image(systemName: interactiveHZValue ? "chevron.right" : "lock")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(HZTheme.tertiaryHZText)
                }
                Text(mealsHZValue.compactMap { DietContentHZ.recipeHZ($0.dietMealHZRecipeID)?.recipeHZName }.joined(separator: " · "))
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .lineLimit(2)
            }
        }
    }

    private func startChallengeHZ(_ challengeHZValue: DietChallengeHZContent) {
        if !storeHZValue.isPremiumHZValue && challengeHZValue.dietChallengeHZDays > 7 {
            paywallHZValue.presentHZ(.dietHZPosition)
            return
        }
        if let progressHZValue, progressHZValue.dietProgressHZChallengeID != challengeIDHZValue {
            conflictChallengeHZValue = DietContentHZ.challengeHZ(progressHZValue.dietProgressHZChallengeID)
            return
        }
        showStartConfirmHZValue = true
    }

    private func reallyStartHZ() {
        let progressHZValue = DietChallengeProgressHZRecord(
            dietProgressHZChallengeID: challengeIDHZValue,
            dietProgressHZStartDate: Calendar.current.startOfDay(for: Date()),
            dietProgressHZCheckedMealIDs: [],
            dietProgressHZFavoriteMealIDs: self.progressHZValue?.dietProgressHZFavoriteMealIDs ?? [],
            dietProgressHZCompleted: false,
            dietProgressHZGroceryChecked: [:]
        )
        Task {
            await storeHZValue.applyQuietlyHZ(.startDietHZChallenge(progressHZValue))
        }
    }
}
