import SwiftUI

struct WelcomeView: View {
    @Environment(AppContainer.self) private var container
    @State private var isVisible = false
    @State private var showDesignSystem = false
    @State private var isLoading = false
    @State private var alertMessage: String?

    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            VStack(spacing: 12) {
                Text("Memoria Vial")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)

                Text("Conducí más atento")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }

            AppButton(title: "Cargar zonas", variant: .primary, isLoading: isLoading) {
                Task { await loadZones() }
            }
            .padding(.horizontal, AppSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .opacity(isVisible ? 1 : 0)
        .animation(.easeIn(duration: 0.6), value: isVisible)
        .onAppear { isVisible = true }
        .overlay(alignment: .topTrailing) {
            Button("DS") { showDesignSystem = true }
                .font(.appLabelSmall)
                .foregroundStyle(Color.appOnSurfaceVariant)
                .padding(AppSpacing.md)
        }
        .sheet(isPresented: $showDesignSystem) {
            DesignSystemShowcase()
        }
        .alert("Zonas cargadas", isPresented: Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )) {
            Button("OK") { alertMessage = nil }
        } message: {
            if let msg = alertMessage { Text(msg) }
        }
    }

    private func loadZones() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let zones = try await container.riskZoneRepository.allZones()
            let first = zones.first?.addressLabel ?? "—"
            alertMessage = "\(zones.count) zonas cargadas.\nPrimera: \(first)"
        } catch {
            alertMessage = "Error: \(error.localizedDescription)"
        }
    }
}

#Preview("Light") {
    WelcomeView()
        .environment(AppContainer())
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    WelcomeView()
        .environment(AppContainer())
        .preferredColorScheme(.dark)
}
