import Foundation

enum Geohash {
    // Standard geohash base32 alphabet (no a, i, l, o)
    nonisolated(unsafe) private static let alphabet: [Character] = Array("0123456789bcdefghjkmnpqrstuvwxyz")
    nonisolated(unsafe) private static let charIndex: [Character: Int] = Dictionary(
        uniqueKeysWithValues: alphabet.enumerated().map { ($0.element, $0.offset) }
    )

    // MARK: - Encode

    nonisolated static func encode(latitude: Double, longitude: Double, precision: Int = 7) -> String {
        var minLat = -90.0, maxLat = 90.0
        var minLon = -180.0, maxLon = 180.0
        var isEven = true // longitude first
        var bits = 0
        var hashValue = 0
        var hash = ""

        while hash.count < precision {
            if isEven {
                let mid = (minLon + maxLon) / 2
                if longitude >= mid { hashValue = (hashValue << 1) | 1; minLon = mid }
                else               { hashValue =  hashValue << 1;       maxLon = mid }
            } else {
                let mid = (minLat + maxLat) / 2
                if latitude >= mid { hashValue = (hashValue << 1) | 1; minLat = mid }
                else               { hashValue =  hashValue << 1;      maxLat = mid }
            }
            isEven.toggle()
            bits += 1

            if bits == 5 {
                hash.append(alphabet[hashValue])
                bits = 0
                hashValue = 0
            }
        }
        return hash
    }

    // MARK: - Decode (returns center + half-error)

    nonisolated static func decode(_ hash: String) -> (lat: Double, lon: Double, latErr: Double, lonErr: Double)? {
        var minLat = -90.0, maxLat = 90.0
        var minLon = -180.0, maxLon = 180.0
        var isEven = true

        for char in hash.lowercased() {
            guard let value = charIndex[char] else { return nil }
            for i in stride(from: 4, through: 0, by: -1) {
                let bit = (value >> i) & 1
                if isEven {
                    let mid = (minLon + maxLon) / 2
                    if bit == 1 { minLon = mid } else { maxLon = mid }
                } else {
                    let mid = (minLat + maxLat) / 2
                    if bit == 1 { minLat = mid } else { maxLat = mid }
                }
                isEven.toggle()
            }
        }

        return (
            lat: (minLat + maxLat) / 2,
            lon: (minLon + maxLon) / 2,
            latErr: (maxLat - minLat) / 2,
            lonErr: (maxLon - minLon) / 2
        )
    }

    // MARK: - Neighbors (8-connected)

    nonisolated static func neighbors(_ hash: String) -> [String] {
        guard let center = decode(hash) else { return [] }
        let precision = hash.count
        let dLat = center.latErr * 2
        let dLon = center.lonErr * 2

        let offsets: [(Double, Double)] = [
            ( dLat,  0),
            ( dLat,  dLon),
            ( 0,     dLon),
            (-dLat,  dLon),
            (-dLat,  0),
            (-dLat, -dLon),
            ( 0,    -dLon),
            ( dLat, -dLon),
        ]

        return offsets.compactMap { (dLa, dLo) in
            let lat = center.lat + dLa
            let lon = center.lon + dLo
            guard lat >= -90, lat <= 90 else { return nil }
            // Wrap longitude around antimeridian
            let wrappedLon = lon < -180 ? lon + 360 : (lon > 180 ? lon - 360 : lon)
            return encode(latitude: lat, longitude: wrappedLon, precision: precision)
        }
    }
}
