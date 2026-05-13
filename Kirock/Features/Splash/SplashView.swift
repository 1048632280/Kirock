import SwiftUI

struct SplashView: View {
    @ObservedObject var viewModel: SplashViewModel
    @EnvironmentObject private var themeManager: ThemeManager

    @State private var isVisible = false

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(themeManager.accent.gradient)
                        .frame(width: 92, height: 92)
                        .shadow(color: themeManager.accent.color.opacity(0.26), radius: 24, x: 0, y: 16)

                    Text("K")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }

                VStack(spacing: 8) {
                    Text("app.name")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.primaryText)

                    Text("splash.slogan")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(AppColors.secondaryText)
                }
            }
            .opacity(isVisible ? 1 : 0)
            .scaleEffect(isVisible ? 1 : 0.96)
            .animation(.easeOut(duration: 0.8), value: isVisible)
        }
        .onAppear {
            isVisible = true
            viewModel.start()
        }
    }
}
