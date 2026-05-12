import Testing
import CoreLocation
@testable import CVP

@Suite("Coordinate2D")
struct CoordinateTests {

    @Test("converts to CLLocationCoordinate2D correctly")
    func clCoordinate() {
        let coord = Coordinate2D(latitude: -34.6037, longitude: -58.3816)
        let cl = coord.clCoordinate
        #expect(abs(cl.latitude  - (-34.6037)) < 0.00001)
        #expect(abs(cl.longitude - (-58.3816)) < 0.00001)
    }

    @Test("hashable — same values produce same hash")
    func hashable() {
        let a = Coordinate2D(latitude: -34.60, longitude: -58.38)
        let b = Coordinate2D(latitude: -34.60, longitude: -58.38)
        #expect(a == b)
        #expect(a.hashValue == b.hashValue)
    }
}
