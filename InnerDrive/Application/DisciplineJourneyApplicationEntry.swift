import Combine
import SwiftUI
import UIKit

@main
struct DisciplineJourneyApplicationEntry: App {
    @StateObject private var journalStore: DisciplineJournalObservableStore
    @Environment(\.scenePhase) private var scenePhase

    init() {
        _journalStore = StateObject(wrappedValue: DisciplineJournalObservableStore())
        let navigationAppearance = UINavigationBarAppearance()
        navigationAppearance.configureWithTransparentBackground()
        let cream = UIColor(red: 229.0 / 255.0, green: 225.0 / 255.0, blue: 218.0 / 255.0, alpha: 1)
        let titleFont = UIFont(name: TextStyleTypographyScale.fellFaceName, size: 20) ?? .systemFont(ofSize: 20)
        navigationAppearance.titleTextAttributes = [.foregroundColor: cream, .font: titleFont]
        UINavigationBar.appearance().standardAppearance = navigationAppearance
        UINavigationBar.appearance().compactAppearance = navigationAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navigationAppearance
        UINavigationBar.appearance().tintColor = cream
    }

    var body: some Scene {
        WindowGroup {
            DisciplineJourneyShellView()
                .environmentObject(journalStore)
                .preferredColorScheme(.dark)
                .tint(DisciplinePaletteColorTokens.violetActionBlue)
                .onAppear {
                    KeyboardDismissalTapInstaller.shared.installOnKeyWindow()
                }
                .onChange(of: scenePhase) { phase in
                    KeyboardDismissalTapInstaller.shared.installOnKeyWindow()
                    if phase != .active {
                        journalStore.persistJournalSnapshot()
                    }
                }
                .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { date in
                    journalStore.refreshDisplayClock(now: date)
                }
        }
    }
}
