import CoreLocation
import OSLog
import Observation

@Observable
@MainActor
final class LocationService: NSObject {
    private let manager = CLLocationManager()
    private var locationContinuation: AsyncStream<UserLocation>.Continuation?
    private var authContinuation: CheckedContinuation<CLAuthorizationStatus, Never>?
    private let logger = Logger(subsystem: "com.memoriavial.app", category: "Location")

    private(set) var authorizationStatus: CLAuthorizationStatus
    private(set) var currentLocation: UserLocation?

    override init() {
        self.authorizationStatus = manager.authorizationStatus
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.distanceFilter = 10
    }

    func requestWhenInUseAuthorization() async -> CLAuthorizationStatus {
        guard authorizationStatus == .notDetermined else { return authorizationStatus }
        return await withCheckedContinuation { continuation in
            authContinuation = continuation
            manager.requestWhenInUseAuthorization()
        }
    }

    func locationStream() -> AsyncStream<UserLocation> {
        let (stream, continuation) = AsyncStream<UserLocation>.makeStream()
        locationContinuation = continuation
        manager.startUpdatingLocation()

        continuation.onTermination = { @Sendable [weak self] _ in
            Task { @MainActor [weak self] in
                self?.manager.stopUpdatingLocation()
                self?.locationContinuation = nil
            }
        }

        return stream
    }
}

extension LocationService: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationStatus = status
            self.authContinuation?.resume(returning: status)
            self.authContinuation = nil
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let raw = locations.last else { return }
        let location = UserLocation(
            coordinate: Coordinate2D(latitude: raw.coordinate.latitude, longitude: raw.coordinate.longitude),
            accuracy: raw.horizontalAccuracy,
            timestamp: raw.timestamp,
            speedMps: raw.speed >= 0 ? raw.speed : nil,
            bearingDegrees: raw.course >= 0 ? raw.course : nil
        )
        Task { @MainActor in
            self.currentLocation = location
            self.locationContinuation?.yield(location)
        }
    }
}
