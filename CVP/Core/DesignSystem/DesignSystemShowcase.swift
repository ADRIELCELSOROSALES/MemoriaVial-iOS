import SwiftUI

struct DesignSystemShowcase: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: AppSpacing.xxl) {
                    colorPaletteSection
                    typographySection
                    componentsSection
                    severitySection
                }
                .padding(AppSpacing.md)
            }
            .background(Color.appBackground)
            .navigationTitle("Design System")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Color palette
    private var colorPaletteSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            showcaseTitle("Paleta de colores")

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                spacing: AppSpacing.sm
            ) {
                colorSwatch(.appPrimary,           "Primary")
                colorSwatch(.appPrimaryContainer,  "PrimaryContainer")
                colorSwatch(.appSecondary,         "Secondary")
                colorSwatch(.appBackground,        "Background")
                colorSwatch(.appSurface,           "Surface")
                colorSwatch(.appSurfaceVariant,    "SurfaceVariant")
                colorSwatch(.appOnSurface,         "OnSurface")
                colorSwatch(.appOnSurfaceVariant,  "OnSurfaceVariant")
                colorSwatch(.appOutline,           "Outline")
                colorSwatch(.severityLow,          "SeverityLow")
                colorSwatch(.severityMedium,       "SeverityMedium")
                colorSwatch(.severityHigh,         "SeverityHigh")
            }
        }
    }

    private func colorSwatch(_ color: Color, _ name: String) -> some View {
        VStack(spacing: AppSpacing.xs) {
            RoundedRectangle(cornerRadius: 8)
                .fill(color)
                .frame(height: 56)
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(Color.appOutline.opacity(0.5), lineWidth: 1)
                }

            Text(name)
                .appText(.labelSmall)
                .foregroundStyle(.appOnSurfaceVariant)
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Typography
    private var typographySection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            showcaseTitle("Tipografía")

            AppCard {
                VStack(alignment: .leading, spacing: 0) {
                    typographyRow("Display Large",  style: .displayLarge)
                    AppDivider()
                    typographyRow("Display Medium", style: .displayMedium)
                    AppDivider()
                    typographyRow("Headline Large", style: .headlineLarge)
                    AppDivider()
                    typographyRow("Headline Medium", style: .headlineMedium)
                    AppDivider()
                    typographyRow("Title Large",    style: .titleLarge)
                    AppDivider()
                    typographyRow("Title Medium",   style: .titleMedium)
                    AppDivider()
                    typographyRow("Body Large",     style: .bodyLarge)
                    AppDivider()
                    typographyRow("Body Medium",    style: .bodyMedium)
                    AppDivider()
                    typographyRow("Label Large",    style: .labelLarge)
                    AppDivider()
                    typographyRow("Label Small",    style: .labelSmall)
                }
            }
        }
    }

    private func typographyRow(_ label: String, style: AppTextStyle) -> some View {
        Text(label)
            .appText(style)
            .foregroundStyle(.appOnSurface)
            .padding(.vertical, AppSpacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Components
    private var componentsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            showcaseTitle("Componentes")

            // Buttons
            AppCard {
                VStack(spacing: AppSpacing.sm) {
                    AppButton(title: "Continuar", variant: .primary) {}
                    AppButton(title: "Ver mapa", variant: .primary, leadingSystemImage: "map.fill") {}
                    AppButton(title: "Cargando...", variant: .primary, isLoading: true) {}
                    AppButton(title: "Cancelar", variant: .secondary) {}
                    AppButton(title: "Más información", variant: .text) {}
                }
            }

            // Chips
            AppCard {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppSpacing.xs) {
                        AppChip(title: "Moto", systemImage: "bicycle", isSelected: true)
                        AppChip(title: "Auto", systemImage: "car.fill")
                        AppChip(title: "Avenida")
                        AppChip(title: "16–19h", systemImage: "clock")
                        AppChip(title: "Martes")
                    }
                }
            }

            // Stats
            AppCard {
                HStack(spacing: AppSpacing.xl) {
                    AppStatItem(value: 140, label: "Siniestros")
                    AppStatItem(value: 3,   label: "Graves",  color: .severityMedium)
                    AppStatItem(value: 1,   label: "Fatales", color: .severityHigh)
                    Spacer()
                }
            }

            // Shimmer
            AppCard {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("Estado de carga")
                        .appText(.labelMedium)
                        .foregroundStyle(.appOnSurfaceVariant)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.appSurfaceVariant)
                        .frame(height: 16)
                        .shimmer()

                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.appSurfaceVariant)
                        .frame(height: 16)
                        .frame(maxWidth: 160, alignment: .leading)
                        .shimmer()
                }
            }
        }
    }

    // MARK: - Severity
    private var severitySection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            showcaseTitle("Niveles de severidad")

            AppCard {
                HStack(spacing: AppSpacing.xl) {
                    ForEach(Severity.allCases, id: \.self) { severity in
                        VStack(spacing: AppSpacing.sm) {
                            AppIconBadge(severity: severity, size: 56)

                            Text(severity.label)
                                .appText(.labelMedium)
                                .foregroundStyle(severity.color)
                        }
                    }
                    Spacer()
                }
            }
        }
    }

    private func showcaseTitle(_ text: String) -> some View {
        Text(text)
            .appText(.headlineMedium)
            .foregroundStyle(.appOnSurface)
    }
}

#Preview("Light") {
    DesignSystemShowcase()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    DesignSystemShowcase()
        .preferredColorScheme(.dark)
}

#Preview("Dynamic Type XL") {
    DesignSystemShowcase()
        .environment(\.dynamicTypeSize, .accessibility3)
}
