import Foundation

struct DetectNearbyZonesUseCase: Sendable {
    let index: GeohashIndex

    nonisolated func callAsFunction(location: UserLocation, radiusMeters: Double = 150) -> [RiskZone] {
        let candidates = index.queryNearby(coordinate: location.coordinate, radiusMeters: radiusMeters)

        // If the user is driving (speed > 5 m/s), filter to zones in front (±90°)
        guard let speed = location.speedMps, speed > 5,
              let bearing = location.bearingDegrees else {
            return candidates
        }

        return candidates.filter { zone in
            let zoneBearing = DistanceUtils.bearingDegrees(from: location.coordinate, to: zone.coordinate)
            return DistanceUtils.angularDifference(bearing, zoneBearing) <= 90
        }
    }
}
