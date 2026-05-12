import UserNotifications
import OSLog
import Observation

@Observable
@MainActor
final class NotificationService {
    private let center = UNUserNotificationCenter.current()
    private let logger = Logger(subsystem: "com.memoriavial.app", category: "Notifications")

    private(set) var isAuthorized = false

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
            return granted
        } catch {
            logger.error("Notification authorization error: \(error)")
            return false
        }
    }

    func sendProximityNotification(for zone: RiskZone) async {
        let content = UNMutableNotificationContent()
        content.title = "Zona de riesgo cercana"
        content.body = "\(zone.addressLabel) · \(zone.incidentCount) siniestros registrados. Manejá con precaución."
        content.sound = .default
        content.interruptionLevel = .timeSensitive

        let request = UNNotificationRequest(
            identifier: "proximity-\(zone.id)",
            content: content,
            trigger: nil
        )

        do {
            try await center.add(request)
        } catch {
            logger.error("Failed to schedule notification for zone \(zone.id): \(error)")
        }
    }

    func cancelAllProximityNotifications() {
        center.removeAllPendingNotificationRequests()
    }
}
