import SwiftUI

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                privacySection(
                    title: "Tu privacidad importa",
                    body: "Memoria Vial fue diseñada con la privacidad como principio central. No recopilamos ni almacenamos datos personales en servidores externos."
                )

                privacySection(
                    title: "Ubicación",
                    body: "La app solicita acceso a tu ubicación únicamente mientras está en uso (\"Cuando se usa la app\"). Tu posición se utiliza de forma local para detectar zonas de riesgo cercanas. Nunca enviamos tu ubicación a ningún servidor externo."
                )

                privacySection(
                    title: "Notificaciones",
                    body: "Las notificaciones son locales: generadas en tu dispositivo cuando te acercás a una zona de riesgo. No requieren una conexión a un servidor push."
                )

                privacySection(
                    title: "Datos de terceros",
                    body: "Los mapas son provistos por OpenFreeMap y renderizados por MapLibre, ambos de código abierto. Las tiles de mapa son solicitadas a servidores públicos; esto implica que la IP del dispositivo puede ser registrada por el proveedor de tiles, al igual que con cualquier app de mapas."
                )

                privacySection(
                    title: "Datos de siniestralidad",
                    body: "Los datos de zonas de riesgo provienen del Observatorio de Movilidad y Seguridad Vial del Gobierno de la Ciudad de Buenos Aires, disponibles como datos abiertos. Son incorporados a la app en compilación y no requieren conexión para ser consultados."
                )

                privacySection(
                    title: "Cómo revocar permisos",
                    body: "Podés gestionar o revocar los permisos de ubicación y notificaciones en cualquier momento desde Ajustes > Privacidad y seguridad en tu dispositivo, o desde la sección de la app en Ajustes del sistema."
                )

                privacySection(
                    title: "Contacto",
                    body: "Si tenés preguntas sobre privacidad o el uso de datos, contactanos a través de Encode Labs."
                )

                Text("Última actualización: mayo 2026")
                    .appText(.bodySmall)
                    .foregroundStyle(.appOnSurfaceVariant)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, AppSpacing.sm)
            }
            .padding(AppSpacing.md)
            .padding(.bottom, AppSpacing.xl)
        }
        .background(Color.appBackground)
        .navigationTitle("Política de privacidad")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func privacySection(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text(title)
                .appText(.titleSmall)
                .foregroundStyle(.appOnSurface)
            Text(body)
                .appText(.bodyMedium)
                .foregroundStyle(.appOnSurfaceVariant)
        }
    }
}
