import SwiftUI

struct AppChip: View {
    let title: String
    var systemImage: String? = nil
    var isSelected: Bool = false

    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            if let icon = systemImage {
                Image(systemName: icon)
                    .font(.appLabelSmall)
            }
            Text(title)
                .appText(.labelMedium)
        }
        .foregroundStyle(isSelected ? Color.appPrimary : Color.appOnSurfaceVariant)
        .padding(.vertical, AppSpacing.xs)
        .padding(.horizontal, AppSpacing.sm)
        .background(isSelected ? Color.appPrimaryContainer : Color.appSurfaceVariant)
        .clipShape(AppShapes.small)
        .animation(.appQuick, value: isSelected)
    }
}

#Preview("Light") {
    HStack(spacing: AppSpacing.sm) {
        AppChip(title: "Moto", systemImage: "bicycle", isSelected: true)
        AppChip(title: "Auto", systemImage: "car.fill")
        AppChip(title: "Avenida")
        AppChip(title: "16–19h", systemImage: "clock")
    }
    .padding()
    .background(Color.appBackground)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    HStack(spacing: AppSpacing.sm) {
        AppChip(title: "Moto", systemImage: "bicycle", isSelected: true)
        AppChip(title: "Auto", systemImage: "car.fill")
    }
    .padding()
    .background(Color.appBackground)
    .preferredColorScheme(.dark)
}
