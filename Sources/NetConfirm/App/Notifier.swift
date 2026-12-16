import Foundation
import UserNotifications

@MainActor
enum Notifier {
    /// 直接运行裸二进制（无 bundle）时 UNUserNotificationCenter 会崩溃，需打包成 .app
    static var available: Bool { Bundle.main.bundleIdentifier != nil }

    static func setup() {
        guard available else { return }
        UNUserNotificationCenter.current().delegate = NotifierDelegate.shared
        requestAuthorization()
    }

    static func requestAuthorization() {
        guard available else { return }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func post(record: CheckRecord) {
        guard available else { return }
        let content = UNMutableNotificationContent()
        let ok = record.status == .ok
        content.title = ok ? L("notify.recovered") : L("notify.bad")
        content.body = record.results.map { r in
            "\(r.family.label): \(r.ip ?? "—") · \(r.statusText)"
        }.joined(separator: "\n")
        content.sound = ok ? nil : .default
        let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req)
    }
}

final class NotifierDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotifierDelegate()

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
