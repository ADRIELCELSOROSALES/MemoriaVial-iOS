import SwiftUI
import MapLibre
import UIKit
import OSLog

@Observable
@MainActor
final class MapViewModel {
    private(set) var zones: [RiskZone] = []
    private(set) var userLocation: UserLocation?
    private(set) var hasLocationPermission = false
    private(set) var isLoadingZones = false
    private(set) var loadError = false
    var currentAlert: RiskZone?
    var camera = MapCamera(
        coordinate: Coordinate2D(latitude: -34.6037, longitude: -58.3816),
        zoom: 12
    )

    // showZones and alertRadiusMeters are backed by SettingsStore for persistence
    var showZones: Bool {
        get { settings.showZones }
        set { settings.showZones = newValue }
    }

    var alertRadiusMeters: Double {
        Double(settings.alertRadiusMeters)
    }

    @ObservationIgnored private weak var mapView: MLNMapView?
    @ObservationIgnored private var locationTask: Task<Void, Never>?
    @ObservationIgnored private var proximityTask: Task<Void, Never>?
    @ObservationIgnored private var proximityService: ProximityDetectionService?
    @ObservationIgnored private var notificationPermissionRequested = false
    @ObservationIgnored private var previousCamera: MapCamera?
    @ObservationIgnored private let locationRepository: any LocationRepository
    @ObservationIgnored private let riskZoneRepository: any RiskZoneRepository
    @ObservationIgnored private let notificationService: NotificationService
    @ObservationIgnored private let shouldNotifyUseCase: ShouldNotifyUseCase
    @ObservationIgnored private let settings: SettingsStore
    @ObservationIgnored private let logger = Logger(subsystem: "com.memoriavial.app", category: "MapViewModel")

    var cameraBinding: Binding<MapCamera> {
        Binding(get: { self.camera }, set: { self.camera = $0 })
    }

    init(
        locationRepository: any LocationRepository,
        riskZoneRepository: any RiskZoneRepository,
        notificationService: NotificationService,
        shouldNotifyUseCase: ShouldNotifyUseCase,
        settings: SettingsStore
    ) {
        self.locationRepository = locationRepository
        self.riskZoneRepository = riskZoneRepository
        self.notificationService = notificationService
        self.shouldNotifyUseCase = shouldNotifyUseCase
        self.settings = settings
    }

    // MARK: - Lifecycle

    func start() async {
        await loadZones()
        startObservingLocation()
        if !notificationPermissionRequested {
            notificationPermissionRequested = true
            _ = await notificationService.requestAuthorization()
        }
    }

    // MARK: - Zones

    func loadZones() async {
        isLoadingZones = true
        loadError = false
        defer { isLoadingZones = false }
        do {
            zones = try await riskZoneRepository.allZones()
            buildProximityService()
            logger.info("Zonas cargadas: \(self.zones.count)")
        } catch {
            loadError = true
            logger.error("Error al cargar zonas: \(error.localizedDescription)")
        }
    }

    func retryLoadZones() {
        Task { await loadZones() }
    }

    // MARK: - Camera

    func centerOnUser() {
        guard let location = userLocation else { return }
        camera = MapCamera(
            coordinate: location.coordinate,
            zoom: 15,
            bearing: camera.bearing,
            pitch: camera.pitch
        )
    }

    func selectZone(_ zone: RiskZone) {
        previousCamera = camera
        camera = MapCamera(coordinate: zone.coordinate, zoom: 16)
    }

    func restorePreviousCamera() {
        guard let prev = previousCamera else { return }
        camera = prev
        previousCamera = nil
    }

    // MARK: - Alert

    func dismissAlert() {
        currentAlert = nil
    }

    // MARK: - Location

    func requestPermission() async {
        _ = await locationRepository.requestAuthorization()
        let status = await locationRepository.authorizationStatus
        hasLocationPermission = (status == .authorizedWhenInUse || status == .authorizedAlways)
        if hasLocationPermission { startObservingLocation() }
    }

    // MARK: - MapView ref

    func setMapView(_ mv: MLNMapView) {
        mapView = mv
    }

    // MARK: - Private

    private func buildProximityService() {
        let index = GeohashIndex(zones: zones)
        let detectUseCase = DetectNearbyZonesUseCase(index: index)
        proximityService = ProximityDetectionService(
            detectUseCase: detectUseCase,
            shouldNotifyUseCase: shouldNotifyUseCase
        )
        startObservingProximityEvents()
    }

    private func startObservingProximityEvents() {
        proximityTask?.cancel()
        guard let service = proximityService else { return }
        proximityTask = Task { [weak self] in
            guard let self else { return }
            for await event in await service.eventStream {
                guard !Task.isCancelled else { break }
                await handleProximityEvent(event)
            }
        }
    }

    private func handleProximityEvent(_ event: ProximityEvent) async {
        guard settings.notificationsEnabled else { return }
        switch event {
        case .entered(let zone):
            if UIApplication.shared.applicationState == .active {
                currentAlert = zone
                if settings.hapticsEnabled {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                }
            } else {
                await notificationService.sendProximityNotification(for: zone)
            }
        }
    }

    private func startObservingLocation() {
        locationTask?.cancel()
        locationTask = Task { [weak self] in
            guard let self else { return }
            let status = await locationRepository.authorizationStatus
            hasLocationPermission = (status == .authorizedWhenInUse || status == .authorizedAlways)
            guard hasLocationPermission else { return }
            for await location in locationRepository.observeLocation() {
                guard !Task.isCancelled else { break }
                userLocation = location
                if let service = proximityService {
                    Task { await service.process(location: location, radiusMeters: alertRadiusMeters) }
                }
            }
        }
    }

    deinit {
        locationTask?.cancel()
        proximityTask?.cancel()
    }
}
