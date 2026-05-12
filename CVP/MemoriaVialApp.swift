import SwiftUI
import OSLog

private let logger = Logger(subsystem: "com.memoriavial.app", category: "App")

@main
struct MemoriaVialApp: App {
    @State private var container = AppContainer()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(container)
                .environment(container.settingsStore)
                .preferredColorScheme(container.settingsStore.themeMode.colorScheme)
        }
    }

    init() {
        logger.info("Memoria Vial iniciando")
    }
}

struct RootView: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        ZStack {
            if container.settingsStore.hasCompletedOnboarding {
                MapView()
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 1.02)),
                        removal:   .opacity.combined(with: .scale(scale: 0.96))
                    ))
            } else {
                OnboardingView(viewModel: container.onboardingViewModel)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.98)),
                        removal:   .opacity.combined(with: .scale(scale: 1.02))
                    ))
            }
        }
        .animation(.appStandard, value: container.settingsStore.hasCompletedOnboarding)
    }
}
