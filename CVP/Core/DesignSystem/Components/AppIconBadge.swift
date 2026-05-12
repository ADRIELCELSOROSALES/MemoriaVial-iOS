import SwiftUI

struct AppIconBadge: View {
    let color: Color
    let systemImage: String
    var size: CGFloat = 44

    init(severity: Severity, systemImage: String? = nil, size: CGFloat = 44) {
        self.color = severity.color
        self.systemImage = systemImage ?? severity.systemImageName
        self.size = size
    }

    init(color: Color, systemImage: String, size: CGFloat = 44) {
        self.color = color
        self.systemImage = systemImage
        self.size = size
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.15))
                .frame(width: size, height: size)

            Image(systemName: systemImage)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundStyle(color)
        }
    }
}

#Preview("Light") {
    HStack(spacing: AppSpacing.lg) {
        AppIconBadge(severity: .low)
        AppIconBadge(severity: .medium)
        AppIconBadge(severity: .high)
        AppIconBadge(color: .appPrimary, systemImage: "map.fill", size: 56)
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    HStack(spacing: AppSpacing.lg) {
        AppIconBadge(severity: .low)
        AppIconBadge(severity: .medium)
        AppIconBadge(severity: .high)
    }
    .padding()
    .background(Color.appBackground)
    .preferredColorScheme(.dark)
}
