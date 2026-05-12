import SwiftUI

enum Severity: String, Codable, Hashable, Sendable, CaseIterable {
    case low, medium, high

    var color: Color {
        switch self {
        case .low:    Color(red: 1.00, green: 0.85, blue: 0.00)
        case .medium: Color(red: 1.00, green: 0.54, blue: 0.00)
        case .high:   Color(red: 0.92, green: 0.17, blue: 0.17)
        }
    }

    var label: String {
        switch self {
        case .low:    "Leve"
        case .medium: "Grave"
        case .high:   "Fatal"
        }
    }

    var systemImageName: String {
        switch self {
        case .low:    "exclamationmark.triangle"
        case .medium: "exclamationmark.triangle.fill"
        case .high:   "exclamationmark.octagon.fill"
        }
    }
}
