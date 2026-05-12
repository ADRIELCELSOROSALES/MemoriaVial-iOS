import Testing
@testable import CVP

@Suite("GeohashIndex")
struct GeohashIndexTests {

    // MARK: - Helpers

    private func makeZone(id: String, lat: Double, lon: Double) -> RiskZone {
        RiskZone(
            id: id,
            name: id,
            coordinate: Coordinate2D(latitude: lat, longitude: lon),
            mortalCount: 0, graveCount: 0, lveCount: 1, period: nil
        )
    }

    // MARK: - queryNearby

    @Test("Returns zone within radius")
    func zoneWithinRadius() {
        let zone = makeZone(id: "1", lat: -34.6037, lon: -58.3816)
        let index = GeohashIndex(zones: [zone])
        // query from the same point
        let results = index.queryNearby(
            coordinate: Coordinate2D(latitude: -34.6037, longitude: -58.3816),
            radiusMeters: 100
        )
        #expect(results.count == 1)
        #expect(results[0].id == "1")
    }

    @Test("Excludes zone outside radius")
    func zoneOutsideRadius() {
        let nearby = makeZone(id: "near",  lat: -34.6037, lon: -58.3816)
        let far    = makeZone(id: "far",   lat: -34.6200, lon: -58.3816) // ~1.8 km away
        let index  = GeohashIndex(zones: [nearby, far])
        let origin = Coordinate2D(latitude: -34.6037, longitude: -58.3816)
        let results = index.queryNearby(coordinate: origin, radiusMeters: 200)
        #expect(results.contains { $0.id == "near" })
        #expect(!results.contains { $0.id == "far" })
    }

    @Test("Zone exactly on boundary edge is included")
    func zoneOnBoundary() {
        // ~148 m north of origin at precision 7 (within cell + neighbor coverage)
        let zone  = makeZone(id: "edge", lat: -34.6024, lon: -58.3816)
        let index = GeohashIndex(zones: [zone])
        let d = DistanceUtils.haversineDistanceMeters(
            from: Coordinate2D(latitude: -34.6037, longitude: -58.3816),
            to: zone.coordinate
        )
        let results = index.queryNearby(
            coordinate: Coordinate2D(latitude: -34.6037, longitude: -58.3816),
            radiusMeters: d + 1
        )
        #expect(results.contains { $0.id == "edge" })
    }

    @Test("Empty index returns empty results")
    func emptyIndex() {
        let index = GeohashIndex(zones: [])
        let results = index.queryNearby(
            coordinate: Coordinate2D(latitude: -34.6037, longitude: -58.3816),
            radiusMeters: 500
        )
        #expect(results.isEmpty)
    }

    @Test("Query returns all zones within radius when multiple present")
    func multipleZonesInRadius() {
        let zones = (0..<5).map {
            makeZone(id: "\($0)", lat: -34.6037 + Double($0) * 0.0001, lon: -58.3816)
        }
        let index = GeohashIndex(zones: zones)
        let results = index.queryNearby(
            coordinate: Coordinate2D(latitude: -34.6037, longitude: -58.3816),
            radiusMeters: 200
        )
        #expect(results.count == 5)
    }

    // MARK: - Performance

    @Test("queryNearby completes in < 10 ms with 10 000 zones")
    func performanceWith10kZones() {
        // Scatter 10 000 zones across CABA
        let zones = (0..<10_000).map { i -> RiskZone in
            let lat = -34.50 - Double(i % 100) * 0.003
            let lon = -58.20 - Double(i / 100) * 0.003
            return makeZone(id: "\(i)", lat: lat, lon: lon)
        }
        let index = GeohashIndex(zones: zones)
        let origin = Coordinate2D(latitude: -34.6037, longitude: -58.3816)
        let clock = ContinuousClock()
        let elapsed = clock.measure {
            _ = index.queryNearby(coordinate: origin, radiusMeters: 150)
        }
        #expect(elapsed < .milliseconds(10))
    }
}
