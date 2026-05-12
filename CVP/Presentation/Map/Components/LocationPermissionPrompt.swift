import SwiftUI

struct LocationPermissionPrompt: View {
    let action: () -> Void

    var body: some View {
        VStack {
            Spacer()

            HStack(spacing: AppSpacing.md) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("Activá la ubicación")
                        .appText(.titleMedium)
                        .foregroundStyle(.appOnSurface)
                    Text("para ver tu posición en el mapa")
                        .appText(.bodySmall)
                        .foregroundStyle(.appOnSurfaceVariant)
                }

                Spacer()

                AppButton(title: "Activar", variant: .primary, isFullWidth: false) {
                    action()
                }
            }
            .padding(AppSpacing.md)
            .background(.regularMaterial, in: AppShapes.large)
            .padding(AppSpacing.md)
        }
    }
}
