import SwiftUI

struct OnboardingPage3: View {
    let viewModel: OnboardingViewModel

    @State private var breathScale: CGFloat = 1.0
    @State private var textOpacity: Double = 0
    @State private var textOffset: CGFloat = 16
    @State private var activateTapped = false
    @State private var skipTapped = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Breathing badge
            AppIconBadge(color: .appPrimary, systemImage: "location.fill", size: 96)
                .scaleEffect(breathScale)
                .onAppear {
                    withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                        breathScale = 1.05
                    }
                }

            Spacer()
                .frame(height: AppSpacing.xl)

            VStack(spacing: AppSpacing.sm) {
                Text("Necesitamos tu ubicación")
                    .appText(.displayMedium)
                    .foregroundStyle(.appOnSurface)
                    .multilineTextAlignment(.center)
                    .opacity(textOpacity)
                    .offset(y: textOffset)

                Text("Solo se usa en tu dispositivo. No guardamos ni enviamos tu ubicación a ningún servidor.")
                    .appText(.bodyLarge)
                    .foregroundStyle(.appOnSurfaceVariant)
                    .multilineTextAlignment(.center)
                    .opacity(textOpacity)
                    .offset(y: textOffset)
                    .animation(.easeOut(duration: 0.45).delay(0.08), value: textOpacity)

                Text("Podés revocar este permiso en cualquier momento desde Ajustes.")
                    .appText(.bodyMedium)
                    .foregroundStyle(.appOnSurfaceVariant.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .opacity(textOpacity)
                    .offset(y: textOffset)
                    .animation(.easeOut(duration: 0.45).delay(0.16), value: textOpacity)
            }
            .padding(.horizontal, AppSpacing.lg)
            .onAppear {
                withAnimation(.easeOut(duration: 0.45).delay(0.2)) {
                    textOpacity = 1
                    textOffset = 0
                }
            }

            Spacer()

            VStack(spacing: AppSpacing.xs) {
                AppButton(title: "Activar ubicación", variant: .primary) {
                    activateTapped.toggle()
                    Task { await viewModel.requestLocationPermission() }
                }
                .sensoryFeedback(.selection, trigger: activateTapped)

                AppButton(title: "Más tarde", variant: .text) {
                    skipTapped.toggle()
                    viewModel.skipPermission()
                }
                .sensoryFeedback(.selection, trigger: skipTapped)
            }
            .padding(.horizontal, AppSpacing.lg)

            Spacer()
                .frame(height: AppSpacing.xl)
        }
    }
}

#Preview {
    OnboardingPage3(viewModel: .init(
        locationService: LocationService(),
        preferences: SettingsStore()
    ))
    .background(Color.appBackground)
}
