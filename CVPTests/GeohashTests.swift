import Testing
@testable import CVP

@Suite("Geohash")
struct GeohashTests {

    // MARK: - Encode

    @Test("Precision 7 produces 7-character hash")
    func encodePrecision7() {
        let hash = Geohash.encode(latitude: -34.6037, longitude: -58.3816, precision: 7)
        #expect(hash.count == 7)
    }

    @Test("Precision 5 produces 5-character hash")
    func encodePrecision5() {
        let hash = Geohash.encode(latitude: -34.6037, longitude: -58.3816, precision: 5)
        #expect(hash.count == 5)
    }

    @Test("Prefix is consistent — higher precision starts with lower precision hash")
    func encodePrefixConsistency() {
        let h5 = Geohash.encode(latitude: -34.6037, longitude: -58.3816, precision: 5)
        let h7 = Geohash.encode(latitude: -34.6037, longitude: -58.3816, precision: 7)
        #expect(h7.hasPrefix(h5))
    }

    @Test("Hash uses only valid base32 characters")
    func encodeValidAlphabet() {
        let alphabet = Set("0123456789bcdefghjkmnpqrstuvwxyz")
        let hash = Geohash.encode(latitude: -34.6037, longitude: -58.3816, precision: 7)
        #expect(hash.allSatisfy { alphabet.contains($0) })
    }

    @Test("Two close coordinates share a common prefix")
    func closeCoordsSharePrefix() {
        let h1 = Geohash.encode(latitude: -34.6037, longitude: -58.3816, precision: 7)
        let h2 = Geohash.encode(latitude: -34.6038, longitude: -58.3817, precision: 7)
        // Points ~14 m apart should share at least 5 characters
        let commonPrefix = zip(h1, h2).prefix(while: { $0 == $1 }).count
        #expect(commonPrefix >= 5)
    }

    // MARK: - Decode

    @Test("Decode returns center within the cell")
    func decodeRoundTrip() throws {
        let lat = -34.6037, lon = -58.3816
        let hash = Geohash.encode(latitude: lat, longitude: lon, precision: 7)
        let decoded = try #require(Geohash.decode(hash))
        // At precision 7, cell is ~76m × 152m; center should be within 100m
        #expect(abs(decoded.lat - lat) < 0.001)
        #expect(abs(decoded.lon - lon) < 0.002)
    }

    @Test("Decode of invalid character returns nil")
    func decodeInvalidReturnsNil() {
        #expect(Geohash.decode("a1b2c3d") == nil) // 'a' not in base32
    }

    @Test("Decode latErr and lonErr are positive")
    func decodeErrorsArePositive() throws {
        let result = try #require(Geohash.decode("69y7pkw"))
        #expect(result.latErr > 0)
        #expect(result.lonErr > 0)
    }

    // MARK: - Neighbors

    @Test("Neighbors returns exactly 8 hashes")
    func neighborsCount() {
        let neighbors = Geohash.neighbors("69y7pkw")
        #expect(neighbors.count == 8)
    }

    @Test("Neighbors are all unique")
    func neighborsUnique() {
        let neighbors = Geohash.neighbors("69y7pkw")
        #expect(Set(neighbors).count == 8)
    }

    @Test("Neighbors have same precision as input")
    func neighborsSamePrecision() {
        let hash = "69y7p"
        let neighbors = Geohash.neighbors(hash)
        #expect(neighbors.allSatisfy { $0.count == hash.count })
    }

    @Test("Neighbors do not include the original hash")
    func neighborsExcludeCenter() {
        let hash = "69y7pkw"
        let neighbors = Geohash.neighbors(hash)
        #expect(!neighbors.contains(hash))
    }

    @Test("Neighbor of neighbor contains original in its neighbors")
    func neighborRelationIsReciprocal() {
        let center = "69y7pkw"
        let neighbor = Geohash.neighbors(center)[0]
        let backNeighbors = Geohash.neighbors(neighbor)
        #expect(backNeighbors.contains(center))
    }
}
