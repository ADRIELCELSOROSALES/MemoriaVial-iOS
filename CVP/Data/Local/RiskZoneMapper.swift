import Foundation

enum RiskZoneMapper {
    nonisolated(unsafe) private static let latRange = -34.80 ... -34.50
    nonisolated(unsafe) private static let lonRange = -58.70 ... -58.20

    nonisolated static func map(from feature: FeatureDTO) -> RiskZone? {
        guard feature.geometry.type == "Point",
              feature.geometry.coordinates.count >= 2 else { return nil }

        let lon = feature.geometry.coordinates[0]
        let lat = feature.geometry.coordinates[1]

        guard latRange.contains(lat), lonRange.contains(lon) else { return nil }

        let props = feature.properties
        let id = props.id ?? UUID().uuidString

        return RiskZone(
            id: id,
            coordinate: Coordinate2D(latitude: lat, longitude: lon),
            crashCount:  props.incidentCount ?? 0,
            mortalCount: props.mortalCount   ?? 0,
            graveCount:  props.graveCount    ?? 0,
            lveCount:    props.lveCount      ?? 0,
            hourRange:   props.hourRange,
            weekday:     props.weekday,
            viaType:     props.viaType,
            victimMode:  props.victimMode,
            commune:     props.commune,
            period:      props.period,
            addressLabel: props.addressLabel ?? "Zona \(id)"
        )
    }

    nonisolated static func map(from collection: FeatureCollectionDTO) -> [RiskZone] {
        collection.features.compactMap { map(from: $0) }
    }
}
