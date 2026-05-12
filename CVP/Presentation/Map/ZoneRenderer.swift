import MapLibre
import OSLog

@MainActor
final class ZoneRenderer {
    private weak var mapView: MLNMapView?
    private var renderedZones: [RiskZone] = []

    private let sourceId      = "zones-source"
    private let layerLow      = "zones-low"
    private let layerMedium   = "zones-medium"
    private let layerHigh     = "zones-high"
    private let logger = Logger(subsystem: "com.memoriavial.app", category: "ZoneRenderer")

    init(mapView: MLNMapView) {
        self.mapView = mapView
    }

    // MARK: - Public API

    func render(zones: [RiskZone]) {
        guard zones != renderedZones else { return }
        guard let mapView, let style = mapView.style else { return }
        renderedZones = zones

        let features: [MLNPointFeature] = zones.map { zone in
            let f = MLNPointFeature()
            f.coordinate = zone.coordinate.clCoordinate
            f.attributes = [
                "id":       zone.id,
                "severity": zone.severity.rawValue,
                "count":    zone.crashCount,
            ]
            return f
        }
        let collection = MLNShapeCollectionFeature(shapes: features)

        if let source = style.source(withIdentifier: sourceId) as? MLNShapeSource {
            source.shape = collection
        } else {
            let source = MLNShapeSource(identifier: sourceId, shape: collection, options: [.clustered: false])
            style.addSource(source)
            addLayers(to: style, source: source)
        }

        logger.debug("Renderizadas \(zones.count) zonas")
    }

    func clear() {
        render(zones: [])
    }

    /// Returns the first RiskZone whose rendered circle was tapped, nil if none.
    func hit(at point: CGPoint) -> RiskZone? {
        guard let mapView else { return nil }
        let layerSet: Set<String> = [layerLow, layerMedium, layerHigh]
        let features = mapView.visibleFeatures(at: point, styleLayerIdentifiers: layerSet)
        guard let id = features.first?.attribute(forKey: "id") as? String else { return nil }
        return renderedZones.first(where: { $0.id == id })
    }

    // MARK: - Private

    private func addLayers(to style: MLNStyle, source: MLNShapeSource) {
        // Data-driven radius using crashCount (median=5, p75=9, p90=16)
        // small: < 8 incidents, medium: 8-15, large: ≥ 16
        let circleRadiusExpr = NSExpression(
            forFunction: "mgl_step:from:stops:",
            arguments: [
                NSExpression(forKeyPath: "count"),
                NSExpression(forConstantValue: NSNumber(value: 12.0)),
                NSExpression(forConstantValue: [
                    NSNumber(value: 8):  NSNumber(value: 18.0),
                    NSNumber(value: 16): NSNumber(value: 26.0),
                ] as NSDictionary),
            ]
        )
        let glowRadiusExpr = NSExpression(
            forFunction: "mgl_step:from:stops:",
            arguments: [
                NSExpression(forKeyPath: "count"),
                NSExpression(forConstantValue: NSNumber(value: 18.0)),
                NSExpression(forConstantValue: [
                    NSNumber(value: 8):  NSNumber(value: 26.0),
                    NSNumber(value: 16): NSNumber(value: 36.0),
                ] as NSDictionary),
            ]
        )

        // yellow = leve, orange = grave, red = fatal
        let specs: [(Severity, String, UIColor)] = [
            (.low,    layerLow,    UIColor(red: 1.00, green: 0.85, blue: 0.00, alpha: 1)),
            (.medium, layerMedium, UIColor(red: 1.00, green: 0.54, blue: 0.00, alpha: 1)),
            (.high,   layerHigh,   UIColor(red: 0.92, green: 0.17, blue: 0.17, alpha: 1)),
        ]

        for (severity, layerId, color) in specs {
            // Outer glow
            let glow = MLNCircleStyleLayer(identifier: "\(layerId)-glow", source: source)
            glow.predicate         = NSPredicate(format: "severity == %@", severity.rawValue)
            glow.circleRadius      = glowRadiusExpr
            glow.circleColor       = NSExpression(forConstantValue: color.withAlphaComponent(0))
            glow.circleBlur        = NSExpression(forConstantValue: NSNumber(value: 0.7))
            glow.circleOpacity     = NSExpression(forConstantValue: NSNumber(value: 0.6))
            glow.circleStrokeWidth = NSExpression(forConstantValue: NSNumber(value: 0))
            glow.circleStrokeColor = NSExpression(forConstantValue: color.withAlphaComponent(0.18))
            style.addLayer(glow)

            // Filled circle
            let circle = MLNCircleStyleLayer(identifier: layerId, source: source)
            circle.predicate         = NSPredicate(format: "severity == %@", severity.rawValue)
            circle.circleRadius      = circleRadiusExpr
            circle.circleColor       = NSExpression(forConstantValue: color)
            circle.circleOpacity     = NSExpression(forConstantValue: NSNumber(value: 0.88))
            circle.circleBlur        = NSExpression(forConstantValue: NSNumber(value: 0.10))
            circle.circleStrokeWidth = NSExpression(forConstantValue: NSNumber(value: 1.5))
            circle.circleStrokeColor = NSExpression(forConstantValue: color.withAlphaComponent(0.45))
            style.addLayer(circle)
        }
    }
}
