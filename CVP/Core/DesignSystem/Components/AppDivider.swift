import SwiftUI

struct AppDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.appOutline)
            .frame(height: 1)
    }
}

#Preview {
    VStack(spacing: AppSpacing.md) {
        Text("Sección A").appText(.titleMedium).foregroundStyle(.appOnSurface)
        AppDivider()
        Text("Sección B").appText(.titleMedium).foregroundStyle(.appOnSurface)
    }
    .padding()
    .background(Color.appSurface)
    .preferredColorScheme(.light)
}
