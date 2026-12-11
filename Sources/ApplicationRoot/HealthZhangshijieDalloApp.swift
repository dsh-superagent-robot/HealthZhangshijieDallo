// Architecture: FunctionalCoreShell
// Layer: Application

import SwiftUI

@main
struct HealthZhangshijieDalloApp: App {
    @StateObject private var storeHZValue: AppHZStore
    @StateObject private var subscriptionHZValue: SubscriptionHZManager
    @StateObject private var healthKitHZValue: HealthKitHZManager
    @StateObject private var notificationHZValue: NotificationHZManager
    @StateObject private var paywallHZValue: PaywallHZCoordinator
    @StateObject private var coordinatorHZValue = AppLifecycleHZCoordinator()
    @Environment(\.scenePhase) private var scenePhaseHZValue

    init() {
        let storeHZInstance = AppHZStore(featureHZValue: RecordsHZAssembly.makeHZFeature())
        _storeHZValue = StateObject(wrappedValue: storeHZInstance)
        _subscriptionHZValue = StateObject(wrappedValue: SubscriptionHZManager(storeHZ: storeHZInstance))
        _healthKitHZValue = StateObject(wrappedValue: HealthKitHZManager(storeHZ: storeHZInstance))
        _notificationHZValue = StateObject(wrappedValue: NotificationHZManager())
        _paywallHZValue = StateObject(wrappedValue: PaywallHZCoordinator())
    }

    var body: some Scene {
        WindowGroup {
            BootstrapHZScreen()
                .environmentObject(storeHZValue)
                .environmentObject(subscriptionHZValue)
                .environmentObject(healthKitHZValue)
                .environmentObject(notificationHZValue)
                .environmentObject(paywallHZValue)
                .onChange(of: scenePhaseHZValue) { newPhaseHZValue in
                    guard newPhaseHZValue == .active else { return }
                    Task {
                        await storeHZValue.resetDailyQuotaIfNeededHZ()
                        await subscriptionHZValue.refreshEntitlementHZ()
                        if healthKitHZValue.isAvailableHZ,
                           storeHZValue.profileHZValue.profileHZHealthKitRequested {
                            await healthKitHZValue.fetchHealthDataHZ()
                        }
                    }
                }
        }
    }
}

@MainActor
final class AppLifecycleHZCoordinator: ObservableObject {}
