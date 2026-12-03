import SwiftUI

struct LaunchSplashAtmosphereScreen: View {
    var body: some View {
        ZStack {
            Image("FuturisticAbstract")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .ignoresSafeArea()
        }
        .disciplineScreenChrome()
    }
}
