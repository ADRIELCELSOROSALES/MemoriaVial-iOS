import Foundation

struct FeatureCollectionDTO {
    let type: String
    let features: [FeatureDTO]
}

struct FeatureDTO {
    let type: String
    let geometry: GeometryDTO
    let properties: PropertiesDTO
}

struct GeometryDTO {
    let type: String
    let coordinates: [Double]
}

struct PropertiesDTO {
    let id: String?
    let incidentCount: Int?
    let lveCount: Int?
    let graveCount: Int?
    let mortalCount: Int?
    let hourRange: String?
    let weekday: String?
    let viaType: String?
    let victimMode: String?
    let addressLabel: String?
    let commune: String?
    let period: String?
}

// Explicit nonisolated init(from:) prevents SWIFT_DEFAULT_ACTOR_ISOLATION=MainActor
// from making the synthesized conformance @MainActor-isolated.

extension FeatureCollectionDTO: Decodable {
    private enum CodingKeys: CodingKey { case type, features }
    nonisolated init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        type     = try c.decode(String.self,       forKey: .type)
        features = try c.decode([FeatureDTO].self, forKey: .features)
    }
}

extension FeatureDTO: Decodable {
    private enum CodingKeys: CodingKey { case type, geometry, properties }
    nonisolated init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        type       = try c.decode(String.self,      forKey: .type)
        geometry   = try c.decode(GeometryDTO.self,   forKey: .geometry)
        properties = try c.decode(PropertiesDTO.self, forKey: .properties)
    }
}

extension GeometryDTO: Decodable {
    private enum CodingKeys: CodingKey { case type, coordinates }
    nonisolated init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        type        = try c.decode(String.self,   forKey: .type)
        coordinates = try c.decode([Double].self, forKey: .coordinates)
    }
}

extension PropertiesDTO: Decodable {
    private enum CodingKeys: String, CodingKey {
        case id
        case incidentCount = "incident_count"
        case lveCount      = "leve_count"
        case graveCount    = "grave_count"
        case mortalCount   = "mortal_count"
        case hourRange     = "predominant_hour_range"
        case weekday       = "predominant_weekday"
        case viaType       = "via_type"
        case victimMode    = "predominant_victim_mode"
        case addressLabel  = "address_label"
        case commune       = "comuna"
        case period
    }
    nonisolated init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id            = try c.decodeIfPresent(String.self, forKey: .id)
        incidentCount = try c.decodeIfPresent(Int.self,    forKey: .incidentCount)
        lveCount      = try c.decodeIfPresent(Int.self,    forKey: .lveCount)
        graveCount    = try c.decodeIfPresent(Int.self,    forKey: .graveCount)
        mortalCount   = try c.decodeIfPresent(Int.self,    forKey: .mortalCount)
        hourRange     = try c.decodeIfPresent(String.self, forKey: .hourRange)
        weekday       = try c.decodeIfPresent(String.self, forKey: .weekday)
        viaType       = try c.decodeIfPresent(String.self, forKey: .viaType)
        victimMode    = try c.decodeIfPresent(String.self, forKey: .victimMode)
        addressLabel  = try c.decodeIfPresent(String.self, forKey: .addressLabel)
        commune       = try c.decodeIfPresent(String.self, forKey: .commune)
        period        = try c.decodeIfPresent(String.self, forKey: .period)
    }
}
