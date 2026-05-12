import Testing
@testable import CVP

@Suite("RiskZone")
struct RiskZoneTests {

    @Test("totalCount sums all categories")
    func totalCount() {
        let zone = RiskZone(id: "t", name: "T",
                            coordinate: .init(latitude: -34.60, longitude: -58.38),
                            mortalCount: 1, graveCount: 2, lveCount: 7, period: nil)
        #expect(zone.totalCount == 10)
    }

    @Test("equality is by id")
    func equalityById() {
        let a = RiskZone(id: "z1", name: "A", coordinate: .init(latitude: -34.60, longitude: -58.38),
                         mortalCount: 1, graveCount: 0, lveCount: 0, period: nil)
        let b = RiskZone(id: "z1", name: "B", coordinate: .init(latitude: -34.61, longitude: -58.39),
                         mortalCount: 0, graveCount: 0, lveCount: 0, period: nil)
        #expect(a == b)
    }
}
