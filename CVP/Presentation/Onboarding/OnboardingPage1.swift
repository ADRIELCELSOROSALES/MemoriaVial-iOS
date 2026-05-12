import SwiftUI

struct OnboardingPage1: View {
    @State private var halo1Scale: CGFloat = 1.0
    @State private var halo1Opacity: Double = 0.5
    @State private var halo2Scale: CGFloat = 1.0
    @State private var halo2Opacity: Double = 0.3
    @State private var textOpacity: Double = 0
    @State private var textOffset: CGFloat = 16

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Pulsing location beacon
            ZStack {
                Circle()
                    .fill(Color.appPrimary.opacity(0.08))
                    .frame(width: 180, height: 180)
                    .scaleEffect(halo2Scale)
                    .opacity(halo2Opacity)

                Circle()
                    .fill(Color.appPrimary.opacity(0.12))
                    .frame(width: 130, height: 130)
                    .scaleEffect(halo1Scale)
                    .opacity(halo1Opacity)

                Circle()
                    .fill(Color.appPrimary)
                    .frame(width: 64, height: 64)

                Image(systemName: "location.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                    halo1Scale = 1.35
                    halo1Opacity = 0
                }
                withAnimation(.easeInOut(duration: 1.6).delay(0.5).repeatForever(autoreverses: true)) {
                    halo2Scale = 1.55
                    halo2Opacity = 0
                }
            }

            Spacer()

            VStack(spacing: AppSpacing.sm) {
                Text("Conducí más atento")
                    .appText(.displayMedium)
                    .foregroundStyle(.appOnSurface)
                    .multilineTextAlignment(.center)

                Text("Memoria Vial te muestra zonas donde se registraron siniestros viales en Buenos Aires, para que sepas dónde extremar la atención.")
                    .appText(.bodyLarge)
                    .foregroundStyle(.appOnSurfaceVariant)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, AppSpacing.lg)
            .opacity(textOpacity)
            .offset(y: textOffset)
            .onAppear {
                withAnimation(.easeOut(duration: 0.45).delay(0.25)) {
                    textOpacity = 1
                    textOffset = 0
                }
            }

            Spacer()
                .frame(height: AppSpacing.xxl)
        }
    }
}

#Preview {
    OnboardingPage1()
        .background(Color.appBackground)
}
