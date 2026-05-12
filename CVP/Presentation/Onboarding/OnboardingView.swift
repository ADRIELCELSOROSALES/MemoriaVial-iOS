import SwiftUI

struct OnboardingView: View {
    @Bindable var viewModel: OnboardingViewModel

    @State private var skipTapped = false

    var body: some View {
        TabView(selection: $viewModel.currentPage) {
            OnboardingPage1()
                .tag(0)
            OnboardingPage2()
                .tag(1)
            OnboardingPage3(viewModel: viewModel)
                .tag(2)
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .background(Color.appBackground)
        .overlay(alignment: .topTrailing) {
            if viewModel.currentPage < 2 {
                Button("Saltar") {
                    skipTapped.toggle()
                    viewModel.skip()
                }
                .font(.appLabelLarge)
                .foregroundStyle(.appOnSurfaceVariant)
                .padding(AppSpacing.md)
                .sensoryFeedback(.selection, trigger: skipTapped)
                .transition(.opacity)
            }
        }
        .animation(.appStandard, value: viewModel.currentPage)
    }
}

#Preview {
    OnboardingView(viewModel: .init(
        locationService: LocationService(),
        preferences: SettingsStore()
    ))
}
