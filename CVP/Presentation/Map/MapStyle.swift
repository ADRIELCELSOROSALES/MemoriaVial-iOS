import Foundation

enum MapStyle {
    case light
    case dark

    var url: URL {
        switch self {
        case .light: URL(string: "https://tiles.openfreemap.org/styles/positron")!
        case .dark:  URL(string: "https://tiles.openfreemap.org/styles/dark")!
        }
    }
}
