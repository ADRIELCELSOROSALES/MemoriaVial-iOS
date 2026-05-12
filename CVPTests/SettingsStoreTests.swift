import Testing
import Foundation
@testable import CVP

// SettingsStore is @MainActor, so the whole suite runs there.
@Suite("SettingsStore") @MainActor
struct SettingsStoreTests {

    // Clean up UserDefaults keys used by SettingsStore before each test by
    // overwriting with known values; @AppStorage reads from UserDefaults.standard.
    private func resetDefaults() {
        let ud = UserDefaults.standard
        ud.removeObject(forKey: "notificationsEnabled")
        ud.removeObject(forKey: "hapticsEnabled")
        ud.removeObject(forKey: "alertRadiusMeters")
        ud.removeObject(forKey: "themeMode")
        ud.removeObject(forKey: "showZones")
    }

    @Test("Default notificationsEnabled is true")
    func defaultNotificationsEnabled() {
        resetDefaults()
        let store = SettingsStore()
        #expect(store.notificationsEnabled == true)
    }

    @Test("Default hapticsEnabled is true")
    func defaultHapticsEnabled() {
        resetDefaults()
        let store = SettingsStore()
        #expect(store.hapticsEnabled == true)
    }

    @Test("Default alertRadiusMeters is 150")
    func defaultAlertRadius() {
        resetDefaults()
        let store = SettingsStore()
        #expect(store.alertRadiusMeters == 150)
    }

    @Test("Default themeMode is system")
    func defaultThemeMode() {
        resetDefaults()
        let store = SettingsStore()
        #expect(store.themeMode == .system)
    }

    @Test("Default showZones is true")
    func defaultShowZones() {
        resetDefaults()
        let store = SettingsStore()
        #expect(store.showZones == true)
    }

    @Test("Setting alertRadiusMeters persists")
    func alertRadiusPersists() {
        resetDefaults()
        let store = SettingsStore()
        store.alertRadiusMeters = 250
        #expect(store.alertRadiusMeters == 250)
        // Also verify it reached UserDefaults
        #expect(UserDefaults.standard.integer(forKey: "alertRadiusMeters") == 250)
    }

    @Test("Setting themeMode persists as raw string")
    func themeModePersists() {
        resetDefaults()
        let store = SettingsStore()
        store.themeMode = .dark
        #expect(store.themeMode == .dark)
        #expect(UserDefaults.standard.string(forKey: "themeMode") == "dark")
    }

    @Test("Disabling notifications persists")
    func notificationsDisabledPersists() {
        resetDefaults()
        let store = SettingsStore()
        store.notificationsEnabled = false
        #expect(store.notificationsEnabled == false)
    }

    @Test("ThemeMode.colorScheme is nil for system")
    func themeModeSystemColorScheme() {
        #expect(ThemeMode.system.colorScheme == nil)
    }

    @Test("ThemeMode.allCases has 3 entries")
    func themeModeAllCases() {
        #expect(ThemeMode.allCases.count == 3)
    }
}
