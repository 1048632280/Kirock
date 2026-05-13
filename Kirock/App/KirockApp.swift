import SwiftUI

@main
struct KirockApp: App {
    @StateObject private var router = AppRouter()
    @StateObject private var themeManager = ThemeManager()

    private let persistenceController = PersistenceController.shared

    init() {
        SessionStore.reset()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(router)
                .environmentObject(themeManager)
                .preferredColorScheme(themeManager.preferredColorScheme)
        }
    }
}

private struct RootView: View {
    @StateObject private var splashViewModel = SplashViewModel()

    var body: some View {
        Group {
            if splashViewModel.isFinished {
                HomeView()
                    .transition(.opacity.combined(with: .scale(scale: 0.985)))
            } else {
                SplashView(viewModel: splashViewModel)
                    .transition(.opacity.combined(with: .scale(scale: 1.015)))
            }
        }
        .animation(.easeInOut(duration: 0.24), value: splashViewModel.isFinished)
    }
}
