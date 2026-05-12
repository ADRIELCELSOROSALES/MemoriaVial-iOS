import SwiftUI

struct AppCard<Content: View>: View {
    var padding: CGFloat = AppSpacing.md
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .padding(padding)
        .background(Color.appSurface)
        .clipShape(AppShapes.large)
        .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
    }
}

#Preview("Light") {
    VStack(spacing: AppSpacing.md) {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text("Zona de riesgo")
                    .appText(.titleMedium)
                    .foregroundStyle(.appOnSurface)
                Text("NAZCA AV. y YERBAL")
                    .appText(.bodyMedium)
                    .foregroundStyle(.appOnSurfaceVariant)
            }
        }
        AppCard(padding: AppSpacing.lg) {
            Text("Card con padding personalizado")
                .appText(.bodySmall)
                .foregroundStyle(.appOnSurfaceVariant)
        }
    }
    .padding()
    .background(Color.appBackground)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    AppCard {
        Text("Card en modo oscuro")
            .appText(.bodyMedium)
            .foregroundStyle(.appOnSurface)
    }
    .padding()
    .background(Color.appBackground)
    .preferredColorScheme(.dark)
}
