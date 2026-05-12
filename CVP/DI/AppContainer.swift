import Observation
import OSLog

@Observable
final class AppContainer {
    private let logger = Logger(subsystem: "com.memoriavial.app", category: "AppContainer")

    let riskZoneRepository: any RiskZoneRepository
    let locationService: LocationService
    let locationRepository: any LocationRepository
    let settingsStore: SettingsStore
    let onboardingViewModel: OnboardingViewModel
    let notificationService: NotificationService
    let shouldNotifyUseCase: ShouldNotifyUseCase

    init() {
        let loader = GeoJsonLoader()
        riskZoneRepository = RiskZoneRepositoryImpl(loader: loader)

        let locService = LocationService()
        locationService = locService
        locationRepository = LocationRepositoryImpl(service: locService)

        let settings = SettingsStore()
        settingsStore = settings

        onboardingViewModel = OnboardingViewModel(
            locationService: locService,
            preferences: settings
        )

        notificationService = NotificationService()
        shouldNotifyUseCase = ShouldNotifyUseCase()

        logger.info("AppContainer inicializado")
    }
}
