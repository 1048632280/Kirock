import SwiftUI

struct SplashView: View {
    @ObservedObject var viewModel: SplashViewModel
    @EnvironmentObject private var themeManager: ThemeManager

    @State private var isVisible = false
    @State private var isLeaving = false

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            VStack(spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(themeManager.accent.gradient)
                        .frame(width: 92, height: 92)
                        .shadow(color: themeManager.accent.color.opacity(0.22), radius: 18, x: 0, y: 12)

                    Circle()
                        .stroke(Color.white.opacity(0.36), lineWidth: 2)
                        .frame(width: 54, height: 54)

                    Text("K")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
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
            .opacity(isLeaving ? 0.18 : isVisible ? 1 : 0)
            .scaleEffect(isLeaving ? 1.025 : isVisible ? 1 : 0.94)
            .animation(.easeOut(duration: 0.34), value: isVisible)
            .animation(.easeInOut(duration: 0.22), value: isLeaving)
        }
        .onAppear {
            isVisible = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.58) {
                isLeaving = true
            }
            viewModel.start()
        }
    }
}
