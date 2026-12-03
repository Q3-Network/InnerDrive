import SwiftUI

struct EdgeBleedHorizontalChipScroller<Content: View>: View {
    @ViewBuilder var content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: ScreenLayoutSpacingScale.compactGap) {
                Color.clear.frame(width: ScreenLayoutSpacingScale.screenHorizontal)
                content
                Color.clear.frame(width: ScreenLayoutSpacingScale.screenHorizontal)
            }
            .padding(.vertical, 8)
        }
        .padding(.horizontal, -ScreenLayoutSpacingScale.screenHorizontal)
    }
}
