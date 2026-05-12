import Foundation

struct GeohashIndex: Sendable {
    private let buckets: [String: [RiskZone]]
    let precision: Int

    init(zones: [RiskZone], precision: Int = 7) {
        self.precision = precision
        var b: [String: [RiskZone]] = [:]
        for zone in zones {
            let key = Geohash.encode(
                latitude: zone.coordinate.latitude,
                longitude: zone.coordinate.longitude,
                precision: precision
            )
            b[key, default: []].append(zone)
        }
        self.buckets = b
    }

    nonisolated func queryNearby(coordinate: Coordinate2D, radiusMeters: Double) -> [RiskZone] {
        let centerHash = Geohash.encode(
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            precision: precision
        )
        let candidates = ([centerHash] + Geohash.neighbors(centerHash))
            .flatMap { buckets[$0] ?? [] }

        return candidates.filter { zone in
            DistanceUtils.haversineDistanceMeters(from: coordinate, to: zone.coordinate) <= radiusMeters
        }
    }
}
