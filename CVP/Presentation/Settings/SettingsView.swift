import SwiftUI

struct SettingsView: View {
    @Environment(SettingsStore.self) private var settings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var settings = settings

        NavigationStack {
            Form {
                Section("Alertas") {
                    Toggle("Notificaciones", isOn: $settings.notificationsEnabled)
                        .tint(.appPrimary)

                    Toggle("Vibración", isOn: $settings.hapticsEnabled)
                        .tint(.appPrimary)
                        .disabled(!settings.notificationsEnabled)

                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        HStack {
                            Text("Distancia de alerta")
                            Spacer()
                            Text("\(settings.alertRadiusMeters) m")
                                .foregroundStyle(.appOnSurfaceVariant)
                        }
                        Slider(
                            value: Binding(
                                get: { Double(settings.alertRadiusMeters) },
                                set: { settings.alertRadiusMeters = Int($0) }
                            ),
                            in: 50...300,
                            step: 25
                        )
                        .tint(.appPrimary)
                    }
                    .padding(.vertical, AppSpacing.xs)
                }

                Section("Apariencia") {
                    Picker("Tema", selection: $settings.themeMode) {
                        ForEach(ThemeMode.allCases, id: \.self) { mode in
                            Text(mode.label).tag(mode)
                        }
                    }

                    Toggle("Mostrar zonas en el mapa", isOn: $settings.showZones)
                        .tint(.appPrimary)
                }

                Section("Información") {
                    NavigationLink("Acerca de Memoria Vial", value: SettingsRoute.about)
                    NavigationLink("Política de privacidad", value: SettingsRoute.privacy)

                    HStack {
                        Text("Versión")
                        Spacer()
                        Text(Bundle.main.appVersion)
                            .foregroundStyle(.appOnSurfaceVariant)
                    }
                }

                Section {
                    Link(destination: URL(string: UIApplication.openSettingsURLString)!) {
                        HStack {
                            Text("Abrir Ajustes del sistema")
                            Spacer()
                            Image(systemName: "arrow.up.forward.app")
                                .foregroundStyle(.appOnSurfaceVariant)
                        }
                    }
                } footer: {
                    Text("Para gestionar permisos de ubicación y notificaciones.")
                }
            }
            .navigationTitle("Configuración")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Listo") { dismiss() }
                        .foregroundStyle(.appPrimary)
                }
            }
            .navigationDestination(for: SettingsRoute.self) { route in
                switch route {
                case .about:   AboutView()
                case .privacy: PrivacyView()
                }
            }
        }
    }
}

enum SettingsRoute: Hashable {
    case about, privacy
}

extension Bundle {
    var appVersion: String {
        infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
}
