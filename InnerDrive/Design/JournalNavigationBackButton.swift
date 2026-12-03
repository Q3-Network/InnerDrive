import SwiftUI

struct JournalNavigationBackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HeaderAssetActionPlate(assetName: "Back", sideLength: 20)
        }
        .buttonStyle(PressedSurfaceButtonStyle())
        .accessibilityLabel("Back")
    }
}
