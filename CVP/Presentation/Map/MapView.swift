import SwiftUI

@MainActor
struct MapView: View {
    @Environment(AppContainer.self) private var container
    @Environment(\.colorScheme) private var colorScheme
    @State private var viewModel: MapViewModel?
    @State private var selectedZone: RiskZone?
    @State private var showSettings = false

    var body: some View {
        ZStack {
            if let viewModel {
                mapContent(viewModel: viewModel)
            } else {
                Color.appBackground.ignoresSafeArea()
                ProgressView()
            }
        }
        .task {
            guard viewModel == nil else { return }
            let vm = MapViewModel(
                locationRepository: container.locationRepository,
                riskZoneRepository: container.riskZoneRepository,
                notificationService: container.notificationService,
                shouldNotifyUseCase: container.shouldNotifyUseCase,
                settings: container.settingsStore
            )
            viewModel = vm
            await vm.start()
        }
        .sheet(item: $selectedZone) { zone in
            ZoneDetailSheet(zone: zone)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .presentationDetents([.large])
        }
        .sensoryFeedback(.impact(weight: .medium, intensity: 0.7), trigger: selectedZone)
        .onChange(of: selectedZone) { oldZone, newZone in
            if let zone = newZone {
                viewModel?.selectZone(zone)
            } else if oldZone != nil {
                viewModel?.restorePreviousCamera()
            }
        }
    }

    @ViewBuilder
    private func mapContent(viewModel: MapViewModel) -> some View {
        @Bindable var vm = viewModel

        MapLibreView(
            camera: vm.cameraBinding,
            userLocation: vm.userLocation,
            zones: vm.zones,
            showZones: vm.showZones,
            styleURL: currentStyleURL,
            onZoneTap: { zone in selectedZone = zone },
            onMapReady: { mapView in vm.setMapView(mapView) }
        )
        .ignoresSafeArea()

        VStack(spacing: 0) {
            MapTopBar(title: "Memoria Vial", onSettingsTap: { showSettings = true })
            Spacer()
        }

        VStack {
            Spacer()
            HStack {
                Spacer()
                VStack(spacing: AppSpacing.sm) {
                    ToggleZonesButton(isOn: $vm.showZones)
                    CenterLocationButton(action: { vm.centerOnUser() })
                }
                .padding(AppSpacing.md)
            }
        }

        if !viewModel.hasLocationPermission {
            LocationPermissionPrompt(
                action: { Task { await viewModel.requestPermission() } }
            )
        }

        // Zone load error
        if viewModel.loadError {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .overlay {
                    ContentUnavailableView(
                        "No se pudieron cargar las zonas",
                        systemImage: "map.circle",
                        description: Text("Verificá tu conexión e intentá de nuevo.")
                    )
                    .background(.regularMaterial, in: AppShapes.large)
                    .padding(AppSpacing.md)
                    .safeAreaPadding(.bottom, AppSpacing.xl)
                    .overlay(alignment: .bottom) {
                        AppButton(title: "Reintentar", variant: .primary) {
                            viewModel.retryLoadZones()
                        }
                        .padding(.horizontal, AppSpacing.lg)
                    }
                }
        }

        // Zone loading indicator (subsequent loads)
        if viewModel.isLoadingZones && !viewModel.zones.isEmpty {
            VStack {
                HStack(spacing: AppSpacing.xs) {
                    ProgressView().scaleEffect(0.75)
                    Text("Actualizando zonas…")
                        .appText(.labelSmall)
                        .foregroundStyle(.appOnSurfaceVariant)
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.sm)
                .background(.regularMaterial, in: Capsule())
                .padding(.top, 80)
                Spacer()
            }
        }

        // Proximity alert banner
        if let alert = viewModel.currentAlert {
            VStack {
                AlertBanner(
                    zone: alert,
                    onTap: {
                        selectedZone = alert
                        viewModel.dismissAlert()
                    },
                    onDismiss: {
                        viewModel.dismissAlert()
                    }
                )
                .padding(.top, AppSpacing.xl)
                Spacer()
            }
            .transition(.move(edge: .top).combined(with: .opacity))
            .zIndex(10)
        }
    }

    private var currentStyleURL: URL {
        colorScheme == .dark ? MapStyle.dark.url : MapStyle.light.url
    }
}

#Preview {
    MapView()
        .environment(AppContainer())
}
