import SwiftUI

struct MapTopBar: View {
    let title: String
    let onSettingsTap: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .appText(.titleMedium)
                .foregroundStyle(.appOnSurface)

            Spacer()

            Button(action: onSettingsTap) {
                Image(systemName: "slider.horizontal.3")
                    .font(.appLabelLarge)
                    .foregroundStyle(.appOnSurface)
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(.regularMaterial, in: AppShapes.large)
        .padding(.horizontal, AppSpacing.md)
        .padding(.top, AppSpacing.xs)
    }
}
