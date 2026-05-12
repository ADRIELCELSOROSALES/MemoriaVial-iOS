import SwiftUI

struct AlertBanner: View {
    let zone: RiskZone
    let onTap: () -> Void
    let onDismiss: () -> Void

    @State private var isVisible = false
    @State private var dismissTask: Task<Void, Never>?
    @AccessibilityFocusState private var isBannerFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            AppIconBadge(
                color: zone.severity.color,
                systemImage: zone.severity.systemImageName,
                size: 36
            )
            .symbolEffect(.pulse, options: .repeating)

            VStack(alignment: .leading, spacing: 2) {
                Text("Zona de riesgo cercana")
                    .appText(.labelMedium)
                    .foregroundStyle(.appOnSurface)
                Text(zone.addressLabel)
                    .appText(.bodySmall)
                    .foregroundStyle(.appOnSurfaceVariant)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                cancelDismiss()
                animateOut()
            } label: {
                Image(systemName: "xmark")
                    .appText(.labelSmall)
                    .foregroundStyle(.appOnSurfaceVariant)
                    .padding(AppSpacing.xs)
            }
            .accessibilityLabel("Cerrar alerta")
        }
        .padding(AppSpacing.md)
        .background(.regularMaterial, in: AppShapes.large)
        .overlay(alignment: .leading) {
            zone.severity.color
                .frame(width: 4)
                .clipShape(.rect(topLeadingRadius: 12, bottomLeadingRadius: 12))
        }
        .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
        .containerRelativeFrame(.horizontal) { length, _ in length - AppSpacing.md * 2 }
        .offset(y: isVisible ? 0 : -200)
        .opacity(isVisible ? 1 : 0)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Zona de riesgo cercana: \(zone.addressLabel). \(zone.incidentCount) siniestros registrados.")
        .accessibilityAddTraits(.isButton)
        .accessibilityFocused($isBannerFocused)
        .onTapGesture {
            cancelDismiss()
            animateOut()
            onTap()
        }
        .sensoryFeedback(.warning, trigger: isVisible)
        .onAppear {
            appear()
            scheduleDismiss()
        }
        .onDisappear {
            cancelDismiss()
        }
    }

    // MARK: - Animation

    private func appear() {
        if reduceMotion {
            isVisible = true
        } else {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                isVisible = true
            }
        }
        // Move VoiceOver focus to the banner after it appears
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(600))
            isBannerFocused = true
        }
    }

    private func scheduleDismiss() {
        dismissTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            animateOut()
        }
    }

    private func cancelDismiss() {
        dismissTask?.cancel()
        dismissTask = nil
    }

    private func animateOut() {
        if reduceMotion {
            isVisible = false
            onDismiss()
        } else {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                isVisible = false
            }
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(400))
                onDismiss()
            }
        }
    }
}
