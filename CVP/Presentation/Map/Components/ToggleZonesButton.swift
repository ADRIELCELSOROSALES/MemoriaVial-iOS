import SwiftUI

struct ToggleZonesButton: View {
    @Binding var isOn: Bool

    @State private var tapped = false

    var body: some View {
        Button {
            tapped.toggle()
            isOn.toggle()
        } label: {
            Image(systemName: isOn ? "eye.fill" : "eye.slash.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(isOn ? Color.appPrimary : Color.appOnSurfaceVariant)
                .contentTransition(.symbolEffect(.replace.byLayer))
                .frame(width: 44, height: 44)
                .background(Color.appSurface)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: tapped)
    }
}
