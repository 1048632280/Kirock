import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var themeManager: ThemeManager
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                topBar

                Spacer(minLength: 28)

                TapButton(
                    isDisabled: viewModel.isButtonDisabled,
                    isSaving: viewModel.isSaving,
                    accent: themeManager.accent,
                    action: viewModel.tap
                )

                Spacer(minLength: 34)

                statsSection
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 28)
            .background(AppColors.background.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .sheet(item: $router.activeSheet, onDismiss: viewModel.refresh) { sheet in
            switch sheet {
            case .calendar:
                CalendarView()
                    .environmentObject(themeManager)
            case .profile:
                ProfileView(onDataChanged: viewModel.refresh)
                    .environmentObject(themeManager)
            }
        }
        .alert(item: Binding(
            get: { viewModel.errorMessage.map { AlertMessage(message: $0) } },
            set: { _ in viewModel.errorMessage = nil }
        )) { alert in
            Alert(
                title: Text("error.title"),
                message: Text(alert.message),
                dismissButton: .default(Text("action.ok"))
            )
        }
        .onAppear(perform: viewModel.refresh)
    }

    private var topBar: some View {
        HStack {
            IconButton(systemName: "calendar") {
                router.present(.calendar)
            }
            .accessibilityLabel(Text("home.calendar"))

            Spacer()

            Text("app.name")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.primaryText)

            Spacer()

            IconButton(systemName: "gearshape") {
                router.present(.profile)
            }
            .accessibilityLabel(Text("home.settings"))
        }
        .padding(.top, 18)
    }

    private var statsSection: some View {
        VStack(spacing: 14) {
            StatsCard(
                title: "stats.total",
                value: viewModel.summary.total,
                layout: .wide,
                accent: themeManager.accent,
                iconName: "number.circle"
            )

            HStack(spacing: 12) {
                StatsCard(title: "stats.today", value: viewModel.summary.today, layout: .compact, accent: themeManager.accent, iconName: "sun.max")
                StatsCard(title: "stats.week", value: viewModel.summary.week, layout: .compact, accent: themeManager.accent, iconName: "clock")
                StatsCard(title: "stats.month", value: viewModel.summary.month, layout: .compact, accent: themeManager.accent, iconName: "calendar")
            }
        }
    }
}

private struct IconButton: View {
    let systemName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(AppColors.primaryText)
                .frame(width: 44, height: 44)
                .background(AppColors.groupedBackground)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

private struct AlertMessage: Identifiable {
    let id = UUID()
    let message: String
}
