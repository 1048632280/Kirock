import Foundation

final class SplashViewModel: ObservableObject {
    @Published var isFinished = false

    func start() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.78) {
            self.isFinished = true
        }
    }
}
