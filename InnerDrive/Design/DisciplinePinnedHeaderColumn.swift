import SwiftUI

struct DisciplinePinnedHeaderColumn<Header: View, Scrolling: View>: View {
    private let header: Header
    private let scrolling: Scrolling

    init(@ViewBuilder header: () -> Header, @ViewBuilder scrolling: () -> Scrolling) {
        self.header = header()
        self.scrolling = scrolling()
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, ScreenLayoutSpacingScale.screenHorizontal)
                .padding(.top, 12)
                .padding(.bottom, ScreenLayoutSpacingScale.regularGap)
                .frame(maxWidth: .infinity, alignment: .leading)
            scrolling
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
}
