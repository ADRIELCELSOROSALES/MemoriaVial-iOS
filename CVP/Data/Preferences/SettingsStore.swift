import SwiftUI
import Observation

// MARK: - ThemeMode

enum ThemeMode: String, Codable, Sendable, CaseIterable {
    case system, light, dark

    var label: String {
        switch self {
        case .system: "Sistema"
        case .light:  "Claro"
        case .dark:   "Oscuro"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light:  .light
        case .dark:   .dark
        }
    }
}

// MARK: - SettingsStore

@Observable
@MainActor
final class SettingsStore {
    @ObservationIgnored @AppStorage("hasCompletedOnboarding") private var _hasCompletedOnboarding = false
    @ObservationIgnored @AppStorage("notificationsEnabled")   private var _notificationsEnabled = true
    @ObservationIgnored @AppStorage("hapticsEnabled")         private var _hapticsEnabled = true
    @ObservationIgnored @AppStorage("alertRadiusMeters")      private var _alertRadiusMeters = 150
    @ObservationIgnored @AppStorage("themeMode")              private var _themeMode = ThemeMode.system.rawValue
    @ObservationIgnored @AppStorage("showZones")              private var _showZones = true

    var hasCompletedOnboarding: Bool {
        get { access(keyPath: \.hasCompletedOnboarding); return _hasCompletedOnboarding }
        set { withMutation(keyPath: \.hasCompletedOnboarding) { _hasCompletedOnboarding = newValue } }
    }

    var notificationsEnabled: Bool {
        get { access(keyPath: \.notificationsEnabled); return _notificationsEnabled }
        set { withMutation(keyPath: \.notificationsEnabled) { _notificationsEnabled = newValue } }
    }

    var hapticsEnabled: Bool {
        get { access(keyPath: \.hapticsEnabled); return _hapticsEnabled }
        set { withMutation(keyPath: \.hapticsEnabled) { _hapticsEnabled = newValue } }
    }

    var alertRadiusMeters: Int {
        get { access(keyPath: \.alertRadiusMeters); return _alertRadiusMeters }
        set { withMutation(keyPath: \.alertRadiusMeters) { _alertRadiusMeters = newValue } }
    }

    var themeMode: ThemeMode {
        get { access(keyPath: \.themeMode); return ThemeMode(rawValue: _themeMode) ?? .system }
        set { withMutation(keyPath: \.themeMode) { _themeMode = newValue.rawValue } }
    }

    var showZones: Bool {
        get { access(keyPath: \.showZones); return _showZones }
        set { withMutation(keyPath: \.showZones) { _showZones = newValue } }
    }
}
