import CoreLocation

protocol LocationRepository: Sendable {
    var authorizationStatus: CLAuthorizationStatus { get async }
    func observeLocation() -> AsyncStream<UserLocation>
    func requestAuthorization() async -> CLAuthorizationStatus
}

@MainActor
final class LocationRepositoryImpl: LocationRepository {
    private let service: LocationService

    init(service: LocationService) {
        self.service = service
    }

    var authorizationStatus: CLAuthorizationStatus {
        get async { service.authorizationStatus }
    }

    func observeLocation() -> AsyncStream<UserLocation> {
        service.locationStream()
    }

    func requestAuthorization() async -> CLAuthorizationStatus {
        await service.requestWhenInUseAuthorization()
    }
}
