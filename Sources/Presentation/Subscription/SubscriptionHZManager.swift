// Architecture: FunctionalCoreShell
// Layer: Presentation / Application

import Foundation
import StoreKit

@MainActor
final class SubscriptionHZManager: ObservableObject {
    @Published private(set) var productsHZ: [Product] = []
    @Published private(set) var isPurchasingHZ = false
    @Published private(set) var productLoadHZFailed = false
    @Published var messageHZ: String?
    @Published var purchaseSuccessHZ = false
    @Published var showSuccessPageHZ = false

    private let storeHZ: AppHZStore
    private var updatesTaskHZ: Task<Void, Never>?
    private var expiryTaskHZ: Task<Void, Never>?

    init(storeHZ: AppHZStore) {
        self.storeHZ = storeHZ
    }

    deinit {
        updatesTaskHZ?.cancel()
        expiryTaskHZ?.cancel()
    }

    func startHZ() async {
        listenForTransactionsHZ()
        await loadProductsHZ()
        await refreshEntitlementHZ()
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-HZPremiumPreview") {
            var stateHZValue = storeHZ.snapshotHZValue.subscriptionHZValue
            if !stateHZValue.subscriptionHZActive {
                stateHZValue.subscriptionHZActive = true
                stateHZValue.subscriptionHZProductID = SubscriptionHZConfig.yearlyProductIDHZ
                stateHZValue.subscriptionHZExpirationDate = Calendar.current.date(byAdding: .year, value: 1, to: Date())
                stateHZValue.subscriptionHZAutoRenews = true
                stateHZValue.subscriptionHZPurchaseType = "debugPreview"
                stateHZValue.subscriptionHZGraceDays = 3
                stateHZValue.subscriptionHZPriceCents = 3999
                stateHZValue.subscriptionHZCurrencyCode = "CNY"
                await storeHZ.replaceSubscriptionHZ(stateHZValue)
            }
        }
        #endif
    }

    func productHZ(for productIDHZValue: String) -> Product? {
        productsHZ.first { $0.id == productIDHZValue }
    }

    func displayPriceHZ(for productIDHZValue: String) -> String {
        if let productHZValue = productHZ(for: productIDHZValue) {
            return productHZValue.displayPrice
        }
        return HZFormatHZ.priceHZ(centsHZValue: SubscriptionHZConfig.fallbackPriceCentsHZ[productIDHZValue], currencyHZValue: "CNY")
    }

    func loadProductsHZ() async {
        do {
            productsHZ = try await Product.products(for: SubscriptionHZConfig.productIDsHZ)
            productLoadHZFailed = productsHZ.isEmpty
        } catch {
            productLoadHZFailed = true
        }
    }

    func purchaseHZ(productIDHZValue: String) async -> PurchaseHZOutcome {
        guard !isPurchasingHZ else { return .busyHZ }
        guard let productHZValue = productHZ(for: productIDHZValue) else {
            messageHZ = "商品信息暂不可用，请稍后重试"
            return .failedHZ("商品未找到")
        }
        isPurchasingHZ = true
        defer { isPurchasingHZ = false }
        do {
            let resultHZValue = try await productHZValue.purchase()
            switch resultHZValue {
            case .success(let verificationHZValue):
                switch verificationHZValue {
                case .verified(let transactionHZValue):
                    await transactionHZValue.finish()
                    await applyTransactionHZ(transactionHZValue, productHZValue: productHZValue)
                    purchaseSuccessHZ = true
                    showSuccessPageHZ = true
                    return .successHZ
                case .unverified:
                    messageHZ = "购买校验失败，请稍后重试"
                    return .failedHZ("购买校验失败")
                }
            case .userCancelled:
                return .cancelledHZ
            case .pending:
                messageHZ = "购买正在等待批准"
                return .pendingHZ
            @unknown default:
                messageHZ = "购买未完成"
                return .failedHZ("未知状态")
            }
        } catch {
            messageHZ = "购买失败：\(error.localizedDescription)"
            return .failedHZ(error.localizedDescription)
        }
    }

    func restoreHZ() async -> RestoreHZOutcome {
        do {
            try await AppStore.sync()
            await refreshEntitlementHZ()
            if storeHZ.isPremiumHZValue {
                messageHZ = "已恢复你的订阅"
                return .restoredHZ
            } else {
                messageHZ = "未找到可恢复的订阅"
                return .emptyHZ
            }
        } catch {
            messageHZ = "无法恢复订阅"
            return .failedHZ(error.localizedDescription)
        }
    }

    func refreshEntitlementHZ() async {
        var latestTransactionHZValue: Transaction?
        for await entitlementHZValue in Transaction.currentEntitlements {
            guard case .verified(let transactionHZValue) = entitlementHZValue else { continue }
            if transactionHZValue.revocationDate == nil,
               transactionHZValue.expirationDate.map({ $0 > Date() }) ?? true {
                if latestTransactionHZValue == nil || (transactionHZValue.expirationDate ?? .distantPast) > (latestTransactionHZValue?.expirationDate ?? .distantPast) {
                    latestTransactionHZValue = transactionHZValue
                }
            }
        }
        if let transactionHZValue = latestTransactionHZValue {
            await applyTransactionHZ(transactionHZValue, productHZValue: nil)
        } else if !storeHZ.isPremiumHZValue {
            var stateHZValue = storeHZ.snapshotHZValue.subscriptionHZValue
            stateHZValue.subscriptionHZActive = false
            await storeHZ.replaceSubscriptionHZ(stateHZValue)
        }
        scheduleExpiryHZ()
    }

    private func applyTransactionHZ(_ transactionHZValue: Transaction, productHZValue: Product?) async {
        var stateHZValue = SubscriptionHZState.defaultHZValue()
        stateHZValue.subscriptionHZActive = true
        stateHZValue.subscriptionHZProductID = transactionHZValue.productID
        stateHZValue.subscriptionHZExpirationDate = transactionHZValue.expirationDate ?? Calendar.current.date(byAdding: .year, value: 1, to: Date())
        stateHZValue.subscriptionHZAutoRenews = transactionHZValue.expirationDate != nil
        stateHZValue.subscriptionHZPurchaseType = transactionHZValue.productType == .autoRenewable ? "autoRenewable" : "nonConsumable"
        stateHZValue.subscriptionHZGraceDays = 3
        stateHZValue.subscriptionHZTrial = transactionHZValue.offerType == .introductory
        if let productHZValue {
            let centsHZValue = NSDecimalNumber(decimal: productHZValue.price * 100).intValue
            stateHZValue.subscriptionHZPriceCents = centsHZValue
            stateHZValue.subscriptionHZCurrencyCode = productHZValue.priceFormatStyle.currencyCode
        }
        stateHZValue.subscriptionHZSealedPayload = try? SubscriptionHZPayload.sealHZ(stateHZValue: stateHZValue)
        await storeHZ.replaceSubscriptionHZ(stateHZValue)
        scheduleExpiryHZ()
    }

    private func listenForTransactionsHZ() {
        updatesTaskHZ?.cancel()
        updatesTaskHZ = Task { [weak self] in
            for await updateHZValue in Transaction.updates {
                guard let self else { return }
                guard case .verified(let transactionHZValue) = updateHZValue else { continue }
                await transactionHZValue.finish()
                if transactionHZValue.revocationDate == nil,
                   transactionHZValue.expirationDate.map({ $0 > Date() }) ?? true {
                    await self.applyTransactionHZ(transactionHZValue, productHZValue: nil)
                }
            }
        }
    }

    private func scheduleExpiryHZ() {
        expiryTaskHZ?.cancel()
        guard let expirationHZValue = storeHZ.snapshotHZValue.subscriptionHZValue.subscriptionHZExpirationDate else { return }
        let calendarHZValue = Calendar.current
        var componentsHZValue = calendarHZValue.dateComponents([.year, .month, .day], from: expirationHZValue)
        componentsHZValue.hour = 0
        componentsHZValue.minute = 0
        componentsHZValue.second = 5
        guard let fireDateHZValue = calendarHZValue.date(from: componentsHZValue), fireDateHZValue > Date() else { return }
        let intervalHZValue = fireDateHZValue.timeIntervalSinceNow
        expiryTaskHZ = Task { [weak self] in
            try? await Task.sleep(for: .seconds(intervalHZValue))
            guard let self else { return }
            await self.refreshEntitlementHZ()
        }
    }
}

enum PurchaseHZOutcome: Equatable {
    case successHZ
    case cancelledHZ
    case pendingHZ
    case failedHZ(String)
    case busyHZ
}

enum RestoreHZOutcome: Equatable {
    case restoredHZ
    case emptyHZ
    case failedHZ(String)
}
