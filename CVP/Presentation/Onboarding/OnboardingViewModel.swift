import Observation

@Observable
@MainActor
final class OnboardingViewModel {
    var currentPage = 0
    var isCompleted = false

    private let locationService: LocationService
    private let preferences: SettingsStore

    init(locationService: LocationService, preferences: SettingsStore) {
        self.locationService = locationService
        self.preferences = preferences
    }

    func nextPage() {
        if currentPage < 2 { currentPage += 1 }
    }

    func skip() {
        complete()
    }

    func requestLocationPermission() async {
        _ = await locationService.requestWhenInUseAuthorization()
        complete()
    }

    func skipPermission() {
        complete()
    }

    private func complete() {
        preferences.hasCompletedOnboarding = true
        isCompleted = true
    }
}
