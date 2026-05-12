import SwiftUI

// MARK: - Font scale
extension Font {
    static let appDisplayLarge  = Font.system(size: 36, weight: .bold,     design: .default)
    static let appDisplayMedium = Font.system(size: 28, weight: .bold,     design: .default)
    static let appHeadlineLarge  = Font.system(size: 22, weight: .semibold, design: .default)
    static let appHeadlineMedium = Font.system(size: 20, weight: .semibold, design: .default)
    static let appTitleLarge  = Font.system(size: 18, weight: .semibold, design: .default)
    static let appTitleMedium = Font.system(size: 16, weight: .semibold, design: .default)
    static let appTitleSmall  = Font.system(size: 14, weight: .semibold, design: .default)
    static let appBodyLarge   = Font.system(size: 16, weight: .regular,  design: .default)
    static let appBodyMedium  = Font.system(size: 14, weight: .regular,  design: .default)
    static let appBodySmall   = Font.system(size: 12, weight: .regular,  design: .default)
    static let appLabelLarge  = Font.system(size: 14, weight: .medium,   design: .default)
    static let appLabelMedium = Font.system(size: 12, weight: .medium,   design: .default)
    static let appLabelSmall  = Font.system(size: 11, weight: .medium,   design: .default)
}

// MARK: - Text style token
enum AppTextStyle {
    case displayLarge, displayMedium
    case headlineLarge, headlineMedium
    case titleLarge, titleMedium, titleSmall
    case bodyLarge, bodyMedium, bodySmall
    case labelLarge, labelMedium, labelSmall

    var font: Font {
        switch self {
        case .displayLarge:   .appDisplayLarge
        case .displayMedium:  .appDisplayMedium
        case .headlineLarge:  .appHeadlineLarge
        case .headlineMedium: .appHeadlineMedium
        case .titleLarge:     .appTitleLarge
        case .titleMedium:    .appTitleMedium
        case .titleSmall:     .appTitleSmall
        case .bodyLarge:      .appBodyLarge
        case .bodyMedium:     .appBodyMedium
        case .bodySmall:      .appBodySmall
        case .labelLarge:     .appLabelLarge
        case .labelMedium:    .appLabelMedium
        case .labelSmall:     .appLabelSmall
        }
    }

    var lineSpacing: CGFloat {
        switch self {
        case .displayLarge, .displayMedium:               4
        case .headlineLarge, .headlineMedium:             3
        case .titleLarge, .titleMedium, .titleSmall:      2
        case .bodyLarge, .bodyMedium, .bodySmall:         4
        case .labelLarge, .labelMedium, .labelSmall:      2
        }
    }
}

// MARK: - View modifier
private struct AppTextModifier: ViewModifier {
    let style: AppTextStyle

    func body(content: Content) -> some View {
        content
            .font(style.font)
            .lineSpacing(style.lineSpacing)
    }
}

extension View {
    func appText(_ style: AppTextStyle) -> some View {
        modifier(AppTextModifier(style: style))
    }
}
