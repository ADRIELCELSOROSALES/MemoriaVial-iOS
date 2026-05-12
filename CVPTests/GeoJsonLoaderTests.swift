import Testing
@testable import CVP

@Suite("GeoJsonLoader")
struct GeoJsonLoaderTests {

    // Minimal valid GeoJSON with one CABA point
    private let validGeoJSON = """
    {
      "type": "FeatureCollection",
      "features": [
        {
          "type": "Feature",
          "geometry": { "type": "Point", "coordinates": [-58.3816, -34.6037] },
          "properties": {
            "id": "test-1",
            "name": "Av. Corrientes y Callao",
            "mortal_count": 1,
            "grave_count": 2,
            "lve_count": 5,
            "period": "2023"
          }
        }
      ]
    }
    """

    private let outsideCABAGeoJSON = """
    {
      "type": "FeatureCollection",
      "features": [
        {
          "type": "Feature",
          "geometry": { "type": "Point", "coordinates": [-59.0, -35.0] },
          "properties": { "id": "far", "name": "Outside", "mortal_count": 0, "grave_count": 0, "lve_count": 0, "period": null }
        }
      ]
    }
    """

    private let corruptGeoJSON = "{ this is not valid JSON }"
    private let emptyCollectionGeoJSON = """
    { "type": "FeatureCollection", "features": [] }
    """

    // MARK: - Tests

    // load(from:) is nonisolated — no await needed

    @Test("Valid GeoJSON with one CABA zone loads correctly")
    func loadsValidGeoJSON() throws {
        let zones = try GeoJsonLoader().load(from: Data(validGeoJSON.utf8))
        #expect(zones.count == 1)
        #expect(zones[0].id == "test-1")
        #expect(zones[0].mortalCount == 1)
        #expect(zones[0].graveCount == 2)
    }

    @Test("Zone outside CABA bounds is filtered out")
    func filtersOutsideCABA() throws {
        let zones = try GeoJsonLoader().load(from: Data(outsideCABAGeoJSON.utf8))
        #expect(zones.isEmpty)
    }

    @Test("Empty feature collection returns empty array")
    func emptyCollectionReturnsEmpty() throws {
        let zones = try GeoJsonLoader().load(from: Data(emptyCollectionGeoJSON.utf8))
        #expect(zones.isEmpty)
    }

    @Test("Corrupt JSON throws corruptData error")
    func corruptJSONThrows() {
        #expect(throws: GeoJsonError.self) {
            try GeoJsonLoader().load(from: Data(corruptGeoJSON.utf8))
        }
    }

    @Test("File not found throws fileNotFound error")
    func fileNotFoundThrows() async {
        let loader = GeoJsonLoader()
        await #expect(throws: GeoJsonError.self) {
            try await loader.load(resourceName: "nonexistent_file_xyz")
        }
    }

    @Test("Nil properties use default values")
    func nilPropertiesUseDefaults() throws {
        let json = """
        {
          "type": "FeatureCollection",
          "features": [{
            "type": "Feature",
            "geometry": { "type": "Point", "coordinates": [-58.3816, -34.6037] },
            "properties": { "id": null, "name": null, "mortal_count": null, "grave_count": null, "lve_count": null, "period": null }
          }]
        }
        """
        let zones = try GeoJsonLoader().load(from: Data(json.utf8))
        let zone = try #require(zones.first)
        #expect(zone.mortalCount == 0)
        #expect(zone.graveCount == 0)
        #expect(zone.lveCount == 0)
        #expect(zone.period == nil)
    }
}
