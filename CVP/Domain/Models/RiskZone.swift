import Foundation

struct RiskZone: Identifiable, Hashable, Sendable {
    let id: String
    let coordinate: Coordinate2D
    let crashCount: Int
    let mortalCount: Int
    let graveCount: Int
    let lveCount: Int
    let hourRange: String?
    let weekday: String?
    let viaType: String?
    let victimMode: String?
    let commune: String?
    let period: String?
    let addressLabel: String

    nonisolated var severity: Severity {
        if mortalCount > 0 { return .high }
        if graveCount  > 0 { return .medium }
        return .low
    }

    nonisolated var totalCount: Int { mortalCount + graveCount + lveCount }
    nonisolated var incidentCount: Int { crashCount }
}
