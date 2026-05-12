import Testing
@testable import CVP

@Suite("RiskZoneMapper")
struct RiskZoneMapperTests {

    private func makeFeature(
        lon: Double = -58.38,
        lat: Double = -34.60,
        mortal: Int = 0,
        grave: Int = 0,
        lve: Int = 0
    ) -> FeatureDTO {
        FeatureDTO(
            type: "Feature",
            geometry: GeometryDTO(type: "Point", coordinates: [lon, lat]),
            properties: PropertiesDTO(id: "1", name: "Test", mortalCount: mortal, graveCount: grave, lveCount: lve, period: "2023")
        )
    }

    @Test("valid CABA point maps correctly")
    func validPointMaps() throws {
        let zone = try #require(RiskZoneMapper.map(from: makeFeature()))
        #expect(zone.id == "1")
        #expect(zone.name == "Test")
        #expect(abs(zone.coordinate.latitude  - (-34.60)) < 0.001)
        #expect(abs(zone.coordinate.longitude - (-58.38)) < 0.001)
    }

    @Test("point outside CABA bounds returns nil")
    func outsideCABAReturnsNil() {
        // Buenos Aires province coordinates, not CABA
        let zone = RiskZoneMapper.map(from: makeFeature(lon: -59.0, lat: -35.0))
        #expect(zone == nil)
    }

    @Test("non-Point geometry returns nil")
    func lineGeometryReturnsNil() {
        let feature = FeatureDTO(
            type: "Feature",
            geometry: GeometryDTO(type: "LineString", coordinates: [-58.38, -34.60]),
            properties: PropertiesDTO(id: "x", name: nil, mortalCount: nil, graveCount: nil, lveCount: nil, period: nil)
        )
        #expect(RiskZoneMapper.map(from: feature) == nil)
    }

    @Test("nil properties fall back to defaults")
    func nilPropertiesFallback() throws {
        let feature = FeatureDTO(
            type: "Feature",
            geometry: GeometryDTO(type: "Point", coordinates: [-58.38, -34.60]),
            properties: PropertiesDTO(id: nil, name: nil, mortalCount: nil, graveCount: nil, lveCount: nil, period: nil)
        )
        let zone = try #require(RiskZoneMapper.map(from: feature))
        #expect(zone.mortalCount == 0)
        #expect(zone.graveCount == 0)
        #expect(zone.lveCount == 0)
    }

    @Test("collection mapping skips invalid features")
    func collectionSkipsInvalid() {
        let collection = FeatureCollectionDTO(type: "FeatureCollection", features: [
            makeFeature(),
            makeFeature(lon: -59.0, lat: -35.0)  // outside CABA
        ])
        let zones = RiskZoneMapper.map(from: collection)
        #expect(zones.count == 1)
    }
}
