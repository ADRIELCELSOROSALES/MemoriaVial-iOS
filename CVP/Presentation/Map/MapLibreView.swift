import SwiftUI
import MapLibre
import CoreLocation

// MARK: - MapCamera

struct MapCamera: Equatable {
    var coordinate: Coordinate2D
    var zoom: Double
    var bearing: Double = 0
    var pitch: Double = 0
}

// MARK: - MapLibreView

struct MapLibreView: UIViewRepresentable {
    @Binding var camera: MapCamera
    let userLocation: UserLocation?
    let zones: [RiskZone]
    let showZones: Bool
    let styleURL: URL
    let onZoneTap: (RiskZone) -> Void
    let onMapReady: (MLNMapView) -> Void

    func makeUIView(context: Context) -> MLNMapView {
        let mapView = MLNMapView(frame: .zero, styleURL: styleURL)
        mapView.delegate = context.coordinator
        mapView.logoView.isHidden = false
        mapView.attributionButton.isHidden = false
        mapView.compassView.compassVisibility = .adaptive
        mapView.scaleBar.isHidden = true
        mapView.showsUserLocation = false

        mapView.setCenter(
            camera.coordinate.clCoordinate,
            zoomLevel: camera.zoom,
            animated: false
        )

        let tap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleTap(_:))
        )
        tap.delegate = context.coordinator
        mapView.addGestureRecognizer(tap)

        return mapView
    }

    func updateUIView(_ mapView: MLNMapView, context: Context) {
        context.coordinator.parent = self

        if mapView.styleURL != styleURL {
            mapView.styleURL = styleURL
        }

        if context.coordinator.lastCamera != camera {
            context.coordinator.lastCamera = camera
            mapView.setCenter(
                camera.coordinate.clCoordinate,
                zoomLevel: camera.zoom,
                animated: true
            )
        }

        let zonesToRender = showZones ? zones : []
        context.coordinator.zoneRenderer?.render(zones: zonesToRender)
        context.coordinator.updateUserLocation(in: mapView)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, MLNMapViewDelegate, UIGestureRecognizerDelegate {
        var parent: MapLibreView
        var lastCamera: MapCamera?
        var zoneRenderer: ZoneRenderer?

        init(parent: MapLibreView) {
            self.parent = parent
        }

        // MARK: Style loaded

        func mapView(_ mapView: MLNMapView, didFinishLoading style: MLNStyle) {
            zoneRenderer = ZoneRenderer(mapView: mapView)
            let zonesToRender = parent.showZones ? parent.zones : []
            zoneRenderer?.render(zones: zonesToRender)

            parent.onMapReady(mapView)
            updateUserLocation(in: mapView)
        }

        // MARK: User location annotation view

        func mapView(_ mapView: MLNMapView, viewFor annotation: MLNAnnotation) -> MLNAnnotationView? {
            guard annotation is UserLocationAnnotation else { return nil }
            let id = "user-puck"
            let view = (mapView.dequeueReusableAnnotationView(withIdentifier: id) as? UserLocationAnnotationView)
                ?? UserLocationAnnotationView(annotation: annotation, reuseIdentifier: id)
            view.scalesWithViewingDistance = false
            return view
        }

        // MARK: User location puck

        func updateUserLocation(in mapView: MLNMapView) {
            let existing = mapView.annotations?.first(where: { $0 is UserLocationAnnotation }) as? UserLocationAnnotation

            guard let location = parent.userLocation else {
                if let existing { mapView.removeAnnotation(existing) }
                return
            }

            if let existing {
                existing.coordinate = location.coordinate.clCoordinate
            } else {
                mapView.addAnnotation(UserLocationAnnotation(userLocation: location))
            }
        }

        // MARK: Tap detection

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let mapView = gesture.view as? MLNMapView else { return }
            let point = gesture.location(in: mapView)
            if let zone = zoneRenderer?.hit(at: point) {
                parent.onZoneTap(zone)
            }
        }

        func gestureRecognizer(_ gr: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            true
        }
    }
}

// MARK: - UserLocationAnnotation

final class UserLocationAnnotation: NSObject, MLNAnnotation {
    var coordinate: CLLocationCoordinate2D
    var title: String? { nil }
    var subtitle: String? { nil }

    init(userLocation: UserLocation) {
        self.coordinate = userLocation.coordinate.clCoordinate
    }
}

// MARK: - UserLocationAnnotationView

final class UserLocationAnnotationView: MLNAnnotationView {
    private let pulseLayer = CAShapeLayer()
    private let dotLayer   = CAShapeLayer()

    override init(annotation: MLNAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        setupLayers()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupLayers() {
        let size: CGFloat = 28
        frame = CGRect(x: 0, y: 0, width: size, height: size)
        backgroundColor = .clear

        pulseLayer.bounds    = bounds
        pulseLayer.position  = CGPoint(x: size / 2, y: size / 2)
        pulseLayer.path      = UIBezierPath(ovalIn: bounds).cgPath
        pulseLayer.fillColor = UIColor.systemBlue.withAlphaComponent(0.22).cgColor
        layer.addSublayer(pulseLayer)

        let dotSize: CGFloat = 14
        let dotRect = CGRect(
            x: (size - dotSize) / 2, y: (size - dotSize) / 2,
            width: dotSize, height: dotSize
        )
        dotLayer.bounds        = dotRect
        dotLayer.position      = CGPoint(x: size / 2, y: size / 2)
        dotLayer.path          = UIBezierPath(ovalIn: CGRect(origin: .zero, size: dotRect.size)).cgPath
        dotLayer.fillColor     = UIColor.systemBlue.cgColor
        dotLayer.shadowColor   = UIColor.black.cgColor
        dotLayer.shadowOffset  = CGSize(width: 0, height: 2)
        dotLayer.shadowRadius  = 4
        dotLayer.shadowOpacity = 0.25
        layer.addSublayer(dotLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard pulseLayer.animation(forKey: "pulse") == nil else { return }
        let scale = CABasicAnimation(keyPath: "transform.scale")
        scale.fromValue = 1.0; scale.toValue = 2.8

        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 0.65; fade.toValue = 0.0

        let group = CAAnimationGroup()
        group.animations     = [scale, fade]
        group.duration       = 1.8
        group.repeatCount    = .infinity
        group.timingFunction = CAMediaTimingFunction(name: .easeOut)
        pulseLayer.add(group, forKey: "pulse")
    }
}
