import SwiftUI

struct AppStatItem: View {
    let value: Int
    let label: String
    var color: Color = .appOnSurface
    var animated: Bool = true

    private var displayValue: Int { animated ? value : 0 }

    var body: some View {
        VStack(spacing: AppSpacing.xxs) {
            Text(displayValue.formatted())
                .appText(.displayMedium)
                .foregroundStyle(color)
                .contentTransition(.numericText())
                .animation(.appStandard, value: displayValue)

            Text(label)
                .appText(.labelMedium)
                .foregroundStyle(.appOnSurfaceVariant)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(displayValue) \(label)")
    }
}

#Preview("Light") {
    HStack(spacing: AppSpacing.xl) {
        AppStatItem(value: 140, label: "Siniestros")
        AppStatItem(value: 3,   label: "Graves",  color: .severityMedium)
        AppStatItem(value: 1,   label: "Fatales", color: .severityHigh)
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    HStack(spacing: AppSpacing.xl) {
        AppStatItem(value: 140, label: "Siniestros")
        AppStatItem(value: 3,   label: "Graves",  color: .severityMedium)
        AppStatItem(value: 1,   label: "Fatales", color: .severityHigh)
    }
    .padding()
    .background(Color.appBackground)
    .preferredColorScheme(.dark)
}
