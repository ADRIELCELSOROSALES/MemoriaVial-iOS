import Foundation

actor ShouldNotifyUseCase {
    private var notifiedZoneIds: Set<String> = []

    func shouldNotify(zoneId: String) -> Bool {
        !notifiedZoneIds.contains(zoneId)
    }

    func markNotified(zoneId: String) {
        notifiedZoneIds.insert(zoneId)
    }

    func clearSession() {
        notifiedZoneIds.removeAll()
    }
}
