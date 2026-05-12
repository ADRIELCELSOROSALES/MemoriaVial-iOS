import SwiftUI

struct OnboardingPage2: View {
    @State private var mapOpacity: Double = 0
    @State private var textOpacity: Double = 0
    @State private var textOffset: CGFloat = 16

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Mini-map canvas
            Canvas { context, size in
                let w = size.width
                let h = size.height
                let streetShading = GraphicsContext.Shading.color(Color.appOutline.opacity(0.35))
                let streetWidth: CGFloat = 18

                // Street grid
                let horizontalYs: [CGFloat] = [h * 0.32, h * 0.58, h * 0.76]
                let verticalXs:   [CGFloat] = [w * 0.22, w * 0.50, w * 0.78]

                for y in horizontalYs {
                    var p = Path()
                    p.move(to: CGPoint(x: 0, y: y))
                    p.addLine(to: CGPoint(x: w, y: y))
                    context.stroke(p, with: streetShading,
                                   style: StrokeStyle(lineWidth: streetWidth, lineCap: .square))
                }
                for x in verticalXs {
                    var p = Path()
                    p.move(to: CGPoint(x: x, y: 0))
                    p.addLine(to: CGPoint(x: x, y: h))
                    context.stroke(p, with: streetShading,
                                   style: StrokeStyle(lineWidth: streetWidth, lineCap: .square))
                }

                // Severity dots at intersections
                let dots: [(CGPoint, Color)] = [
                    (CGPoint(x: w * 0.22, y: h * 0.32), .severityLow),
                    (CGPoint(x: w * 0.50, y: h * 0.58), .severityMedium),
                    (CGPoint(x: w * 0.78, y: h * 0.76), .severityHigh),
                ]

                for (center, color) in dots {
                    let haloR: CGFloat = 20
                    let haloRect = CGRect(x: center.x - haloR, y: center.y - haloR,
                                         width: haloR * 2, height: haloR * 2)
                    context.fill(Circle().path(in: haloRect), with: .color(color.opacity(0.22)))

                    let dotR: CGFloat = 9
                    let dotRect = CGRect(x: center.x - dotR, y: center.y - dotR,
                                        width: dotR * 2, height: dotR * 2)
                    context.fill(Circle().path(in: dotRect), with: .color(color))
                }
            }
            .frame(width: 220, height: 160)
            .background(Color.appSurface)
            .clipShape(AppShapes.large)
            .shadow(color: .black.opacity(0.06), radius: 12, y: 4)
            .opacity(mapOpacity)
            .onAppear {
                withAnimation(.easeOut(duration: 0.4).delay(0.1)) {
                    mapOpacity = 1
                }
            }

            Spacer()

            VStack(spacing: AppSpacing.sm) {
                Text("Datos públicos, memoria colectiva")
                    .appText(.displayMedium)
                    .foregroundStyle(.appOnSurface)
                    .multilineTextAlignment(.center)

                Text("Trabajamos con datos oficiales del Observatorio de Movilidad de la Ciudad. Donde el humano olvida, el sistema recuerda.")
                    .appText(.bodyLarge)
                    .foregroundStyle(.appOnSurfaceVariant)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, AppSpacing.lg)
            .opacity(textOpacity)
            .offset(y: textOffset)
            .onAppear {
                withAnimation(.easeOut(duration: 0.45).delay(0.3)) {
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
    OnboardingPage2()
        .background(Color.appBackground)
}
