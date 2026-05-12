import SwiftUI

enum AppButtonVariant {
    case primary, secondary, text
}

struct AppButton: View {
    let title: String
    var variant: AppButtonVariant = .primary
    var isLoading: Bool = false
    var leadingSystemImage: String? = nil
    var isFullWidth: Bool = true
    let action: () -> Void

    private var backgroundColor: Color {
        switch variant {
        case .primary:   .appPrimary
        case .secondary: .clear
        case .text:      .clear
        }
    }

    private var foregroundColor: Color {
        switch variant {
        case .primary:   .white
        case .secondary: .appPrimary
        case .text:      .appPrimary
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.xs) {
                if let icon = leadingSystemImage, !isLoading {
                    Image(systemName: icon)
                        .font(.appLabelLarge)
                }
                if isLoading {
                    ProgressView()
                        .tint(foregroundColor)
                        .scaleEffect(0.85)
                } else {
                    Text(title)
                        .font(.appLabelLarge)
                }
            }
            .foregroundStyle(foregroundColor)
            .padding(.vertical, 14)
            .padding(.horizontal, 24)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(backgroundColor)
            .clipShape(AppShapes.medium)
            .overlay {
                if variant == .secondary {
                    AppShapes.medium
                        .strokeBorder(.appPrimary, lineWidth: 1.5)
                }
            }
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(isLoading)
    }
}

private struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.appQuick, value: configuration.isPressed)
    }
}

#Preview("Light") {
    VStack(spacing: AppSpacing.md) {
        AppButton(title: "Continuar", variant: .primary) {}
        AppButton(title: "Cargando...", variant: .primary, isLoading: true) {}
        AppButton(title: "Ver mapa", variant: .primary, leadingSystemImage: "map.fill") {}
        AppButton(title: "Cancelar", variant: .secondary) {}
        AppButton(title: "Más información", variant: .text) {}
    }
    .padding()
    .background(Color.appBackground)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    VStack(spacing: AppSpacing.md) {
        AppButton(title: "Continuar", variant: .primary) {}
        AppButton(title: "Cancelar", variant: .secondary) {}
        AppButton(title: "Más información", variant: .text) {}
    }
    .padding()
    .background(Color.appBackground)
    .preferredColorScheme(.dark)
}
