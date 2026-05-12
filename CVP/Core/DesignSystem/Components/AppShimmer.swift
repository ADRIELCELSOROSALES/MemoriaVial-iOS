import SwiftUI

private struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -0.8

    func body(content: Content) -> some View {
        content
            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: .clear,                location: 0.0),
                        .init(color: .white.opacity(0.45),  location: 0.35),
                        .init(color: .white.opacity(0.60),  location: 0.50),
                        .init(color: .white.opacity(0.45),  location: 0.65),
                        .init(color: .clear,                location: 1.0),
                    ],
                    startPoint: UnitPoint(x: phase, y: 0),
                    endPoint: UnitPoint(x: phase + 0.8, y: 0)
                )
                .blendMode(.screen)
                .allowsHitTesting(false)
            }
            .onAppear {
                withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                    phase = 1.0
                }
            }
    }
}

extension View {
    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
}

#Preview {
    VStack(spacing: AppSpacing.md) {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.appSurfaceVariant)
            .frame(height: 18)
            .shimmer()

        RoundedRectangle(cornerRadius: 8)
            .fill(Color.appSurfaceVariant)
            .frame(height: 18)
            .frame(maxWidth: 180, alignment: .leading)
            .shimmer()

        RoundedRectangle(cornerRadius: 8)
            .fill(Color.appSurfaceVariant)
            .frame(height: 18)
            .frame(maxWidth: 120, alignment: .leading)
            .shimmer()
    }
    .padding()
    .background(Color.appBackground)
    .preferredColorScheme(.light)
}
