// Architecture: FunctionalCoreShell
// Layer: Presentation / Application

import Foundation
import UserNotifications
import UIKit

@MainActor
final class NotificationHZManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    @Published var authorizationStatusHZ: String = "notDetermined"
    @Published var permissionDeniedHZ = false

    private let centerHZ = UNUserNotificationCenter.current()

    override init() {
        super.init()
        centerHZ.delegate = self
    }

    func refreshStatusHZ() async {
        let settingsHZValue = await centerHZ.notificationSettings()
        switch settingsHZValue.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            authorizationStatusHZ = "authorized"
            permissionDeniedHZ = false
        case .denied:
            authorizationStatusHZ = "denied"
            permissionDeniedHZ = true
        case .notDetermined:
            authorizationStatusHZ = "notDetermined"
            permissionDeniedHZ = false
        @unknown default:
            authorizationStatusHZ = "unknown"
        }
    }

    @discardableResult
    func requestAuthorizationHZ() async -> Bool {
        do {
            let grantedHZValue = try await centerHZ.requestAuthorization(options: [.alert, .sound])
            await refreshStatusHZ()
            return grantedHZValue
        } catch {
            await refreshStatusHZ()
            return false
        }
    }

    func openSettingsHZ() {
        guard let urlHZValue = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(urlHZValue)
    }

    func scheduleHabitRemindersHZ(habitHZValue: HabitHZRecord) async {
        let identifierHZValue = habitHZValue.habitHZNotificationRequestID
        centerHZ.removePendingNotificationRequests(withIdentifiers: [identifierHZValue])
        centerHZ.removeDeliveredNotifications(withIdentifiers: [identifierHZValue])
        guard authorizationStatusHZ == "authorized" else { return }
        for reminderHZValue in habitHZValue.habitHZReminders where reminderHZValue.reminderHZEnabled {
            let contentHZValue = UNMutableNotificationContent()
            contentHZValue.title = "习惯提醒"
            contentHZValue.body = "该进行「\(habitHZValue.habitHZName)」了！"
            contentHZValue.sound = .default
            contentHZValue.targetContentIdentifier = "Habit"
            contentHZValue.userInfo = ["targetContentIdentifier": "Habit"]
            var triggerHZValue: UNNotificationTrigger?
            if habitHZValue.habitHZRepeat.repeatHZWeekly {
                let weekdaysHZValue = habitHZValue.habitHZRepeat.repeatHZWeekdays
                if weekdaysHZValue.filter({ $0 }).count == 7 || weekdaysHZValue.allSatisfy({ $0 == weekdaysHZValue.first }) {
                    var componentsHZValue = DateComponents()
                    componentsHZValue.hour = reminderHZValue.reminderHZHour
                    componentsHZValue.minute = reminderHZValue.reminderHZMinute
                    triggerHZValue = UNCalendarNotificationTrigger(dateMatching: componentsHZValue, repeats: true)
                } else {
                    for dayIndexHZValue in weekdaysHZValue.indices where weekdaysHZValue[dayIndexHZValue] {
                        var componentsHZValue = DateComponents()
                        componentsHZValue.weekday = dayIndexHZValue + 2 > 7 ? 1 : dayIndexHZValue + 2
                        componentsHZValue.hour = reminderHZValue.reminderHZHour
                        componentsHZValue.minute = reminderHZValue.reminderHZMinute
                        triggerHZValue = UNCalendarNotificationTrigger(dateMatching: componentsHZValue, repeats: true)
                        if let triggerHZValue {
                            let requestHZValue = UNNotificationRequest(
                                identifier: "\(identifierHZValue)-\(dayIndexHZValue)",
                                content: contentHZValue, trigger: triggerHZValue
                            )
                            try? await centerHZ.add(requestHZValue)
                        }
                    }
                    continue
                }
            } else {
                var componentsHZValue = DateComponents()
                componentsHZValue.hour = reminderHZValue.reminderHZHour
                componentsHZValue.minute = reminderHZValue.reminderHZMinute
                triggerHZValue = UNCalendarNotificationTrigger(dateMatching: componentsHZValue, repeats: true)
            }
            guard let triggerHZValue else { continue }
            let requestHZValue = UNNotificationRequest(
                identifier: "\(identifierHZValue)-\(reminderHZValue.reminderHZID.uuidString)",
                content: contentHZValue, trigger: triggerHZValue
            )
            try? await centerHZ.add(requestHZValue)
        }
    }

    func removeHabitRemindersHZ(habitHZValue: HabitHZRecord) {
        centerHZ.removePendingNotificationRequests(withIdentifiers: [habitHZValue.habitHZNotificationRequestID])
    }

    func scheduleDailyReminderHZ(hourHZValue: Int, minuteHZValue: Int) async {
        var componentsHZValue = DateComponents()
        componentsHZValue.hour = hourHZValue
        componentsHZValue.minute = minuteHZValue
        let contentHZValue = UNMutableNotificationContent()
        contentHZValue.title = "脉迹"
        contentHZValue.body = "花一分钟了解今天的心率状态吧。"
        contentHZValue.sound = .default
        let triggerHZValue = UNCalendarNotificationTrigger(dateMatching: componentsHZValue, repeats: true)
        let requestHZValue = UNNotificationRequest(identifier: "dailyHZReminder", content: contentHZValue, trigger: triggerHZValue)
        try? await centerHZ.add(requestHZValue)
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let contentHZValue = response.notification.request.content
        if contentHZValue.targetContentIdentifier == "Habit"
            || (contentHZValue.userInfo["targetContentIdentifier"] as? String) == "Habit" {
            NotificationCenter.default.post(name: .habitNotificationHZOpened, object: nil)
        }
        completionHandler()
    }
}

extension Notification.Name {
    static let habitNotificationHZOpened = Notification.Name("habitNotificationHZOpened")
}
