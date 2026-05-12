import Foundation
import OSLog

protocol RiskZoneRepository: Sendable {
    func allZones() async throws -> [RiskZone]
}

actor RiskZoneRepositoryImpl: RiskZoneRepository {
    private let loader: GeoJsonLoader
    private let logger = Logger(subsystem: "com.memoriavial.app", category: "RiskZoneRepository")
    private var cache: [RiskZone]?

    init(loader: GeoJsonLoader) {
        self.loader = loader
    }

    func allZones() async throws -> [RiskZone] {
        if let cached = cache {
            logger.debug("Devolviendo \(cached.count) zonas desde caché")
            return cached
        }
        let zones = try await loader.load()
        cache = zones
        return zones
    }
}
