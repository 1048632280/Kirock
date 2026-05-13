import Foundation

final class SplashViewModel: ObservableObject {
    @Published var isFinished = false

    func start() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            self.isFinished = true
        }
    }
}
