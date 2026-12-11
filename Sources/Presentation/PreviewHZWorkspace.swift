// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

enum HZRootTab: String, CaseIterable {
    case dashboardHZTab
    case testsHZTab

    var titleHZ: String {
        switch self {
        case .dashboardHZTab: "心率"
        case .testsHZTab: "测试"
        }
    }

    var symbolHZ: String {
        switch self {
        case .dashboardHZTab: "heart.fill"
        case .testsHZTab: "square.grid.2x2.fill"
        }
    }
}

enum HZRoute: Hashable {
    case measureTypesHZRoute
    case achievementsHZRoute
    case metricDetailHZRoute(MetricHZ, UUID?)
    case habitsHZRoute
    case loveHZRoute
    case dietHZRoute
    case testGroupHZRoute(String)
    case testDetailHZRoute(Int)
    case heartRiskHZRoute
    case heartHealthHZRoute
    case articleHZRoute(String)
    case habitSettingsHZRoute(UUID?)
    case loveCalendarHZRoute
    case nutritionHZRoute
}

struct PreviewHZWorkspace: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var subscriptionHZValue: SubscriptionHZManager
    @EnvironmentObject private var healthKitHZValue: HealthKitHZManager
    @EnvironmentObject private var notificationHZValue: NotificationHZManager
    @EnvironmentObject private var paywallHZValue: PaywallHZCoordinator

    @State private var selectedTabHZValue: HZRootTab = .dashboardHZTab
    @State private var pathHZValue = NavigationPath()
    @State private var showSettingsHZValue = false
    @State private var showMessagesHZValue = false
    @State private var dismissedBannerIDHZValue: UUID?

    var body: some View {
        NavigationStack(path: $pathHZValue) {
            Group {
                switch selectedTabHZValue {
                case .dashboardHZTab:
                    DashboardHZView(
                        onMeasureHZValue: { pathHZValue.append(HZRoute.measureTypesHZRoute) },
                        onOpenSettingsHZValue: { showSettingsHZValue = true },
                        onOpenMessagesHZValue: { showMessagesHZValue = true },
                        onNavigateHZValue: { routeHZValue in pathHZValue.append(routeHZValue) }
                    )
                case .testsHZTab:
                    TestsHZView(onNavigateHZValue: { routeHZValue in pathHZValue.append(routeHZValue) })
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: HZRoute.self) { routeHZValue in
                destinationHZ(routeHZValue)
            }
        }
        .tint(HZTheme.heartHZRed)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if pathHZValue.isEmpty {
                HZTabBarHZ(selectedHZValue: $selectedTabHZValue)
            }
        }
        .fullScreenCover(item: $paywallHZValue.activeHZPosition) { positionHZValue in
            PaywallHZView(positionHZValue: positionHZValue)
        }
        .sheet(isPresented: $showSettingsHZValue) {
            NavigationStack {
                SettingsHZView()
            }
            .environmentObject(storeHZValue)
            .environmentObject(subscriptionHZValue)
            .environmentObject(healthKitHZValue)
            .environmentObject(notificationHZValue)
            .environmentObject(paywallHZValue)
        }
        .sheet(isPresented: $showMessagesHZValue) {
            InAppMessagesHZView()
                .environmentObject(storeHZValue)
        }
        .overlay(alignment: .top) {
            if let bannerHZValue = unreadMessageHZValue, bannerHZValue.messageHZID != dismissedBannerIDHZValue {
                InAppBannerHZ(messageHZValue: bannerHZValue) {
                    dismissedBannerIDHZValue = bannerHZValue.messageHZID
                }
                .padding(.top, 6)
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(20)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .measureFlowHZFinished)) { _ in
            selectedTabHZValue = .dashboardHZTab
            pathHZValue = NavigationPath()
        }
        .onReceive(NotificationCenter.default.publisher(for: .habitNotificationHZOpened)) { _ in
            pathHZValue.append(HZRoute.habitsHZRoute)
        }
        .onReceive(NotificationCenter.default.publisher(for: .settingsOpenHabitsHZ)) { _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                pathHZValue.append(HZRoute.habitsHZRoute)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .settingsOpenLoveHZ)) { _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                pathHZValue.append(HZRoute.loveHZRoute)
            }
        }
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("-HZInitialTabTests") {
                selectedTabHZValue = .testsHZTab
            }
        }
        .task {
            await subscriptionHZValue.startHZ()
            await notificationHZValue.refreshStatusHZ()
            if healthKitHZValue.isAvailableHZ {
                await healthKitHZValue.refreshStatusHZ()
            }
        }
    }

    private var unreadMessageHZValue: InAppMessageHZRecord? {
        storeHZValue.snapshotHZValue.inAppMessageHZRecords
            .filter { !$0.messageHZIsRead }
            .sorted { $0.messageHZDate > $1.messageHZDate }
            .first
    }

    @ViewBuilder
    private func destinationHZ(_ routeHZValue: HZRoute) -> some View {
        switch routeHZValue {
        case .measureTypesHZRoute:
            MeasureTypeHZView()
        case .achievementsHZRoute:
            AchievementsHZView()
        case .metricDetailHZRoute(let metricHZValue, let measurementIDHZValue):
            MetricDetailHZView(metricHZValue: metricHZValue, measurementIDHZValue: measurementIDHZValue)
        case .habitsHZRoute:
            HabitsHZView()
        case .habitSettingsHZRoute(let habitIDHZValue):
            HabitEditorHZView(habitIDHZValue: habitIDHZValue)
        case .loveHZRoute:
            SelfLoveHZView()
        case .loveCalendarHZRoute:
            SelfLoveHZView()
        case .dietHZRoute, .nutritionHZRoute:
            DietHZView()
        case .testGroupHZRoute(let groupIDHZValue):
            TestGroupHZView(groupIDHZValue: groupIDHZValue)
        case .testDetailHZRoute(let testIDHZValue):
            TestDetailHZView(testIDHZValue: testIDHZValue)
        case .heartRiskHZRoute:
            HeartRiskHZView()
        case .heartHealthHZRoute:
            HeartHealthHZView()
        case .articleHZRoute(let articleIDHZValue):
            ArticleReaderHZView(articleIDHZValue: articleIDHZValue)
        }
    }
}

struct HZTabBarHZ: View {
    @Binding var selectedHZValue: HZRootTab
    @Environment(\.colorScheme) private var colorSchemeHZValue

    var body: some View {
        HStack(spacing: 0) {
            ForEach(HZRootTab.allCases, id: \.self) { tabHZValue in
                Button {
                    selectedHZValue = tabHZValue
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tabHZValue.symbolHZ)
                            .font(.system(size: 21, weight: .semibold))
                            .foregroundStyle(selectedHZValue == tabHZValue ? HZTheme.heartHZRed : HZTheme.tertiaryHZText)
                            .symbolRenderingMode(.hierarchical)
                        Text(tabHZValue.titleHZ)
                            .font(.hzCaption2.weight(.semibold))
                            .foregroundStyle(selectedHZValue == tabHZValue ? HZTheme.heartHZRed : HZTheme.tertiaryHZText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 9)
                    .padding(.bottom, 7)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(tabHZValue == .dashboardHZTab ? "tabDashboard" : "tabTests")
            }
        }
        .background(
            HZTheme.tabBarHZBackground
                .shadow(color: Color.black.opacity(colorSchemeHZValue == .dark ? 0.4 : 0.08), radius: 12, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
