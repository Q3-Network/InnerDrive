import SwiftUI
import WebKit

struct PrivacyPolicyReadingSheet: View {
    static let baseURL = "https://stotech.pro"
    static let path = "/about/privacy"
    static let url = URL(string: baseURL + path)!

    let onClose: () -> Void
    @State private var isLoading = true

    var body: some View {
        ZStack {
            DisciplinePaletteColorTokens.deepNightNavy.ignoresSafeArea()
            VStack(spacing: 0) {
                ZStack {
                    Text("Privacy Policy")
                        .font(TextStyleTypographyScale.sectionTitle())
                        .foregroundColor(DisciplinePaletteColorTokens.frostCreamText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    HStack {
                        Color.clear.frame(width: 44, height: 44)
                        Spacer()
                        Color.clear.frame(width: 44, height: 44)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)
                .padding(.bottom, 8)
                ZStack {
                    PrivacyPolicyWebContentView(
                        pageURL: Self.url,
                        onFinishedLoading: { isLoading = false },
                        onClose: onClose
                    )
                    if isLoading {
                        ProgressView()
                            .tint(.accentColor)
                    }
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}
