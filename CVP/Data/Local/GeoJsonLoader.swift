import Foundation
import OSLog

actor GeoJsonLoader {
    private let logger = Logger(subsystem: "com.memoriavial.app", category: "GeoJsonLoader")
    private let signposter = OSSignposter(subsystem: "com.memoriavial.app", category: "Performance")
    private let bundle: Bundle

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    // MARK: - Public API

    func load(resourceName: String = "risk_zones") async throws -> [RiskZone] {
        logger.info("Cargando GeoJSON: \(resourceName)")

        guard let url = bundle.url(forResource: resourceName, withExtension: "geojson") else {
            logger.error("Archivo no encontrado: \(resourceName).geojson")
            throw GeoJsonError.fileNotFound(resourceName)
        }

        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            throw GeoJsonError.fileNotFound(resourceName)
        }

        let parseState = signposter.beginInterval("parseGeoJSON", id: signposter.makeSignpostID())
        let zones = try Self.decode(data: data)
        signposter.endInterval("parseGeoJSON", parseState)

        let low    = zones.filter { $0.severity == .low    }.count
        let medium = zones.filter { $0.severity == .medium }.count
        let high   = zones.filter { $0.severity == .high   }.count
        logger.info("GeoJSON cargado: \(zones.count) zonas | low=\(low) medium=\(medium) high=\(high)")

        return zones
    }

    // Test helper: skip bundle lookup and decode data directly.
    // nonisolated so tests can call without await.
    nonisolated func load(from data: Data) throws -> [RiskZone] {
        try Self.decode(data: data)
    }

    // MARK: - Private

    nonisolated private static func decode(data: Data) throws -> [RiskZone] {
        let collection: FeatureCollectionDTO
        do {
            collection = try JSONDecoder().decode(FeatureCollectionDTO.self, from: data)
        } catch {
            throw GeoJsonError.corruptData(error.localizedDescription)
        }
        return RiskZoneMapper.map(from: collection)
    }
}

// MARK: - Errors

enum GeoJsonError: LocalizedError, Equatable {
    case fileNotFound(String)
    case corruptData(String)

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let name):
            "No se encontró el archivo \(name).geojson en el bundle"
        case .corruptData(let msg):
            "El archivo de zonas está dañado y no puede leerse: \(msg)"
        }
    }
}
