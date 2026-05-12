import CoreLocation

struct UserLocation: Sendable {
    let coordinate: Coordinate2D
    let accuracy: CLLocationAccuracy
    let timestamp: Date
    let speedMps: Double?       // nil when unavailable (CLLocation.speed < 0)
    let bearingDegrees: Double? // nil when unavailable (CLLocation.course < 0)
}
