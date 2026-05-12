import SwiftUI

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                appIcon
                titleSection
                philosophySection
                dataSourceSection
                disclaimerSection
                contactSection
            }
            .padding(AppSpacing.md)
            .padding(.bottom, AppSpacing.xl)
        }
        .background(Color.appBackground)
        .navigationTitle("Acerca de")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Sections

    private var appIcon: some View {
        Image(systemName: "map.circle.fill")
            .font(.system(size: 80))
            .foregroundStyle(.appPrimary)
            .padding(.top, AppSpacing.lg)
    }

    private var titleSection: some View {
        VStack(spacing: AppSpacing.xs) {
            Text("Memoria Vial")
                .appText(.displayMedium)
                .foregroundStyle(.appOnSurface)
            Text("Versión \(Bundle.main.appVersion)")
                .appText(.bodySmall)
                .foregroundStyle(.appOnSurfaceVariant)
        }
    }

    private var philosophySection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("Nuestra filosofía")
                .appText(.titleMedium)
                .foregroundStyle(.appOnSurface)
            Text("Memoria Vial no asume que el humano conduce mal, sino que es limitado y repetitivo. Donde el humano olvida, el sistema recuerda. Donde el humano reacciona tarde, el sistema anticipa.")
                .appText(.bodyMedium)
                .foregroundStyle(.appOnSurfaceVariant)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var dataSourceSection: some View {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                Text("Fuente de datos")
                    .appText(.titleSmall)
                    .foregroundStyle(.appOnSurface)
                Text("Observatorio de Movilidad y Seguridad Vial — Gobierno de la Ciudad de Buenos Aires")
                    .appText(.bodyMedium)
                    .foregroundStyle(.appOnSurfaceVariant)
                Text("data.buenosaires.gob.ar")
                    .appText(.bodySmall)
                    .foregroundStyle(.appPrimary)
            }
        }
    }

    private var disclaimerSection: some View {
        Text("Esta app es informativa y no reemplaza la atención al conducir. Siempre manejá con precaución.")
            .appText(.bodySmall)
            .foregroundStyle(.appOnSurfaceVariant)
            .multilineTextAlignment(.center)
            .padding(.horizontal, AppSpacing.lg)
    }

    private var contactSection: some View {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                Text("Contacto")
                    .appText(.titleSmall)
                    .foregroundStyle(.appOnSurface)
                Text("Encode Labs · Buenos Aires, Argentina")
                    .appText(.bodyMedium)
                    .foregroundStyle(.appOnSurfaceVariant)
            }
        }
    }
}
