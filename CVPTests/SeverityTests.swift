import Testing
@testable import CVP

@Suite("Severity")
struct SeverityTests {

    @Test("mortalCount > 0 → high")
    func mortalMakesHigh() {
        let zone = RiskZone(id: "t", name: "T", coordinate: .init(latitude: -34.60, longitude: -58.38),
                            mortalCount: 1, graveCount: 0, lveCount: 0, period: nil)
        #expect(zone.severity == .high)
    }

    @Test("graveCount >= 3 → high")
    func threeGravesMakesHigh() {
        let zone = RiskZone(id: "t", name: "T", coordinate: .init(latitude: -34.60, longitude: -58.38),
                            mortalCount: 0, graveCount: 3, lveCount: 0, period: nil)
        #expect(zone.severity == .high)
    }

    @Test("graveCount == 1 → medium")
    func oneGraveMakesMedium() {
        let zone = RiskZone(id: "t", name: "T", coordinate: .init(latitude: -34.60, longitude: -58.38),
                            mortalCount: 0, graveCount: 1, lveCount: 5, period: nil)
        #expect(zone.severity == .medium)
    }

    @Test("no mortal, no grave → low")
    func onlyLveMakesLow() {
        let zone = RiskZone(id: "t", name: "T", coordinate: .init(latitude: -34.60, longitude: -58.38),
                            mortalCount: 0, graveCount: 0, lveCount: 10, period: nil)
        #expect(zone.severity == .low)
    }

    @Test("all zeroes → low")
    func zeroesMakeLow() {
        let zone = RiskZone(id: "t", name: "T", coordinate: .init(latitude: -34.60, longitude: -58.38),
                            mortalCount: 0, graveCount: 0, lveCount: 0, period: nil)
        #expect(zone.severity == .low)
    }
}
