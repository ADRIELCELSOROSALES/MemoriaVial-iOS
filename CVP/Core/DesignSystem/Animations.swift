import SwiftUI

extension Animation {
    static let appQuick     = Animation.smooth(duration: 0.2)
    static let appStandard  = Animation.smooth(duration: 0.3)
    static let appEmphasized = Animation.spring(response: 0.4, dampingFraction: 0.8)
    static let appBouncy    = Animation.bouncy(duration: 0.5)
}
