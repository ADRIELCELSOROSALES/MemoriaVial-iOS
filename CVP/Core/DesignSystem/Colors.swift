import SwiftUI

// MARK: - Color (direct access: Color.appPrimary)

extension Color {
    static let appPrimary          = Color("AppPrimary")
    static let appPrimaryContainer = Color("AppPrimaryContainer")
    static let appSecondary        = Color("AppSecondary")
    static let appBackground       = Color("AppBackground")
    static let appSurface          = Color("AppSurface")
    static let appSurfaceVariant   = Color("AppSurfaceVariant")
    static let appOnSurface        = Color("AppOnSurface")
    static let appOnSurfaceVariant = Color("AppOnSurfaceVariant")
    static let appOutline          = Color("AppOutline")
    static let severityLow         = Color("SeverityLow")
    static let severityMedium      = Color("SeverityMedium")
    static let severityHigh        = Color("SeverityHigh")
}

// MARK: - ShapeStyle (implicit access: .appPrimary in foregroundStyle / background)
// Needed because SWIFT_DEFAULT_ACTOR_ISOLATION=MainActor prevents implicit member
// resolution of Color extensions in ShapeStyle protocol contexts (Xcode 26 beta).

extension ShapeStyle where Self == Color {
    static var appPrimary: Color          { Color("AppPrimary") }
    static var appPrimaryContainer: Color { Color("AppPrimaryContainer") }
    static var appSecondary: Color        { Color("AppSecondary") }
    static var appBackground: Color       { Color("AppBackground") }
    static var appSurface: Color          { Color("AppSurface") }
    static var appSurfaceVariant: Color   { Color("AppSurfaceVariant") }
    static var appOnSurface: Color        { Color("AppOnSurface") }
    static var appOnSurfaceVariant: Color { Color("AppOnSurfaceVariant") }
    static var appOutline: Color          { Color("AppOutline") }
    static var severityLow: Color         { Color("SeverityLow") }
    static var severityMedium: Color      { Color("SeverityMedium") }
    static var severityHigh: Color        { Color("SeverityHigh") }
}
