import Testing
@testable import CVP

@Suite("DetectNearbyZonesUseCase")
struct DetectNearbyZonesUseCaseTests {

    // MARK: - Helpers

    private func makeZone(id: String, lat: Double, lon: Double) -> RiskZone {
        RiskZone(
            id: id, name: id,
            coordinate: Coordinate2D(latitude: lat, longitude: lon),
            mortalCount: 0, graveCount: 0, lveCount: 1, period: nil
        )
    }

    private func makeLocation(
        lat: Double, lon: Double,
        speed: Double? = nil, bearing: Double? = nil
    ) -> UserLocation {
        UserLocation(
            coordinate: Coordinate2D(latitude: lat, longitude: lon),
            accuracy: 10,
            timestamp: .now,
            speedMps: speed,
            bearingDegrees: bearing
        )
    }

    // MARK: - Tests

    @Test("Returns all zones in radius when walking (no speed filter)")
    func noSpeedReturnsAll() {
        let zone = makeZone(id: "z1", lat: -34.6037, lon: -58.3816)
        let index = GeohashIndex(zones: [zone])
        let useCase = DetectNearbyZonesUseCase(index: index)
        let location = makeLocation(lat: -34.6037, lon: -58.3816, speed: nil)
        let results = useCase(location: location, radiusMeters: 200)
        #expect(results.contains { $0.id == "z1" })
    }

    @Test("Returns all zones when slow (speed ≤ 5 m/s)")
    func slowSpeedNoFilter() {
        let zone = makeZone(id: "z1", lat: -34.6035, lon: -58.3816) // slightly north
        let index = GeohashIndex(zones: [zone])
        let useCase = DetectNearbyZonesUseCase(index: index)
        // 5 m/s = exactly the threshold
        let location = makeLocation(lat: -34.6037, lon: -58.3816, speed: 5.0, bearing: 180) // facing south
        let results = useCase(location: location, radiusMeters: 200)
        // At 5 m/s, no bearing filter applied — zone should appear regardless of direction
        #expect(results.contains { $0.id == "z1" })
    }

    @Test("Bearing filter removes zones behind when driving fast")
    func bearingFilterRemovesBehindZones() {
        // Zone is directly south (~110 m)
        let zoneSouth = makeZone(id: "south", lat: -34.6047, lon: -58.3816)
        let index = GeohashIndex(zones: [zoneSouth])
        let useCase = DetectNearbyZonesUseCase(index: index)
        // Heading north (0°), driving at 15 m/s
        let location = makeLocation(lat: -34.6037, lon: -58.3816, speed: 15, bearing: 0)
        let results = useCase(location: location, radiusMeters: 200)
        // South zone is at ~180° from heading 0° → angular diff ≈ 180° > 90° → excluded
        #expect(results.isEmpty)
    }

    @Test("Bearing filter keeps zones ahead when driving fast")
    func bearingFilterKeepsAheadZones() {
        // Zone is directly north (~110 m)
        let zoneNorth = makeZone(id: "north", lat: -34.6028, lon: -58.3816)
        let index = GeohashIndex(zones: [zoneNorth])
        let useCase = DetectNearbyZonesUseCase(index: index)
        // Heading north (0°), driving at 15 m/s
        let location = makeLocation(lat: -34.6037, lon: -58.3816, speed: 15, bearing: 0)
        let results = useCase(location: location, radiusMeters: 200)
        // North zone is at ~0° → angular diff ≈ 0° ≤ 90° → included
        #expect(results.contains { $0.id == "north" })
    }

    @Test("No bearing provided skips filter even at high speed")
    func noBearingSkipsFilter() {
        let zone = makeZone(id: "z", lat: -34.6047, lon: -58.3816)
        let index = GeohashIndex(zones: [zone])
        let useCase = DetectNearbyZonesUseCase(index: index)
        let location = makeLocation(lat: -34.6037, lon: -58.3816, speed: 20, bearing: nil)
        let results = useCase(location: location, radiusMeters: 200)
        #expect(results.contains { $0.id == "z" })
    }
}
