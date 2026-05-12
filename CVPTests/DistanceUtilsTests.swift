import Testing
@testable import CVP

@Suite("DistanceUtils")
struct DistanceUtilsTests {

    // MARK: - Haversine

    @Test("Distance from a point to itself is zero")
    func samePointIsZero() {
        let bsas = Coordinate2D(latitude: -34.6037, longitude: -58.3816)
        let d = DistanceUtils.haversineDistanceMeters(from: bsas, to: bsas)
        #expect(d == 0)
    }

    @Test("Distance BSAS–Córdoba is approximately 644 km")
    func bsasToCordoba() {
        let bsas    = Coordinate2D(latitude: -34.6037, longitude: -58.3816)
        let cordoba = Coordinate2D(latitude: -31.4201, longitude: -64.1888)
        let d = DistanceUtils.haversineDistanceMeters(from: bsas, to: cordoba)
        // known value ~644 000 m, allow ±2 km tolerance
        #expect(abs(d - 644_000) < 2_000)
    }

    @Test("100 m north displacement measures ~100 m")
    func oneHundredMetersNorth() {
        let origin = Coordinate2D(latitude: -34.6037, longitude: -58.3816)
        // ~0.0009° lat ≈ 100 m
        let north  = Coordinate2D(latitude: -34.6028, longitude: -58.3816)
        let d = DistanceUtils.haversineDistanceMeters(from: origin, to: north)
        #expect(d > 90 && d < 110)
    }

    @Test("Distance is symmetric")
    func symmetry() {
        let a = Coordinate2D(latitude: -34.6037, longitude: -58.3816)
        let b = Coordinate2D(latitude: -34.6100, longitude: -58.4000)
        let ab = DistanceUtils.haversineDistanceMeters(from: a, to: b)
        let ba = DistanceUtils.haversineDistanceMeters(from: b, to: a)
        #expect(abs(ab - ba) < 0.001)
    }

    // MARK: - Bearing

    @Test("Due north bearing is 0°")
    func bearingNorth() {
        let origin = Coordinate2D(latitude: 0, longitude: 0)
        let north  = Coordinate2D(latitude: 10, longitude: 0)
        let b = DistanceUtils.bearingDegrees(from: origin, to: north)
        #expect(abs(b - 0) < 0.001 || abs(b - 360) < 0.001)
    }

    @Test("Due east bearing is 90°")
    func bearingEast() {
        let origin = Coordinate2D(latitude: 0, longitude: 0)
        let east   = Coordinate2D(latitude: 0, longitude: 10)
        let b = DistanceUtils.bearingDegrees(from: origin, to: east)
        #expect(abs(b - 90) < 0.01)
    }

    @Test("Due south bearing is 180°")
    func bearingSouth() {
        let origin = Coordinate2D(latitude: 0, longitude: 0)
        let south  = Coordinate2D(latitude: -10, longitude: 0)
        let b = DistanceUtils.bearingDegrees(from: origin, to: south)
        #expect(abs(b - 180) < 0.001)
    }

    @Test("Due west bearing is 270°")
    func bearingWest() {
        let origin = Coordinate2D(latitude: 0, longitude: 0)
        let west   = Coordinate2D(latitude: 0, longitude: -10)
        let b = DistanceUtils.bearingDegrees(from: origin, to: west)
        #expect(abs(b - 270) < 0.01)
    }

    // MARK: - Angular difference

    @Test("Angular difference across 0/360 boundary")
    func angularDifferenceWraps() {
        // 10° and 350° are 20° apart
        let diff = DistanceUtils.angularDifference(10, 350)
        #expect(abs(diff - 20) < 0.001)
    }

    @Test("Angular difference is at most 180°")
    func angularDifferenceMax180() {
        let diff = DistanceUtils.angularDifference(90, 270)
        #expect(abs(diff - 180) < 0.001)
    }

    @Test("Angular difference is symmetric")
    func angularDifferenceSymmetric() {
        let ab = DistanceUtils.angularDifference(30, 120)
        let ba = DistanceUtils.angularDifference(120, 30)
        #expect(abs(ab - ba) < 0.001)
    }

    @Test("Angular difference of same heading is 0")
    func angularDifferenceSame() {
        #expect(DistanceUtils.angularDifference(45, 45) == 0)
    }
}
