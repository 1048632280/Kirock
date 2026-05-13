import SwiftUI

struct ProfileView: View {
    @Environment(\.presentationMode) private var presentationMode
    @EnvironmentObject private var themeManager: ThemeManager
    @StateObject private var viewModel = ProfileViewModel()

    @State private var isShowingClearConfirmation = false
    @State private var isShowingFinalClearConfirmation = false

    let onDataChanged: () -> Void

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 22) {
                    ThemePicker()
                    AppearancePicker()
                    ExportPanel(isExporting: viewModel.isExporting) { format in
                        viewModel.export(format: format)
                    }
                    DangerPanel {
                        isShowingClearConfirmation = true
                    }
                }
                .padding(22)
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle(Text("profile.title"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("action.done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
        .navigationViewStyle(.stack)
        .sheet(item: $viewModel.exportedFile) { file in
            DocumentExporter(url: file.url)
        }
        .alert(isPresented: $isShowingClearConfirmation) {
            Alert(
                title: Text("clear.first.title"),
                message: Text("clear.first.message"),
                primaryButton: .destructive(Text("clear.first.confirm")) {
                    isShowingFinalClearConfirmation = true
                },
                secondaryButton: .cancel()
            )
        }
        .alert(isPresented: $isShowingFinalClearConfirmation) {
            Alert(
                title: Text("clear.second.title"),
                message: Text("clear.second.message"),
                primaryButton: .destructive(Text("action.clear")) {
                    viewModel.clearAll {
                        onDataChanged()
                    }
                },
                secondaryButton: .cancel()
            )
        }
    }
}
