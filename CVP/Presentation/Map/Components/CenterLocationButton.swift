import SwiftUI

struct CenterLocationButton: View {
    let action: () -> Void

    @State private var tapped = false

    var body: some View {
        Button {
            tapped.toggle()
            action()
        } label: {
            Image(systemName: "location.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.appPrimary)
                .symbolEffect(.bounce, value: tapped)
                .frame(width: 56, height: 56)
                .background(Color.appSurface)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: tapped)
    }
}
