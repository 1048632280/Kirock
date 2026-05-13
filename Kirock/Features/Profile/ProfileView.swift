import SwiftUI

struct ProfileView: View {
    @Environment(\.presentationMode) private var presentationMode
    @EnvironmentObject private var themeManager: ThemeManager
    @StateObject private var viewModel = ProfileViewModel()

    @State private var activeAlert: ProfileAlert?
    @State private var activeSheet: ProfileSheet?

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
                    ImportPanel(isImporting: viewModel.isImporting) {
                        activeSheet = .importer
                    }
                    DangerPanel {
                        activeAlert = .clearFirst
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
        .onChange(of: viewModel.exportedFile) { file in
            if let file {
                activeSheet = .exporter(file)
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .exporter(let file):
                DocumentExporter(url: file.url)
            case .importer:
                DocumentImporter { url in
                    activeSheet = nil
                    viewModel.importFile(at: url) {
                        onDataChanged()
                    }
                }
            }
        }
        .onChange(of: viewModel.importMessage) { message in
            if let message {
                activeAlert = .importSuccess(message)
            }
        }
        .onChange(of: viewModel.errorMessage) { message in
            if let message {
                activeAlert = .error(message)
            }
        }
        .alert(item: $activeAlert) { alert in
            switch alert {
            case .clearFirst:
                return Alert(
                    title: Text("clear.first.title"),
                    message: Text("clear.first.message"),
                    primaryButton: .destructive(Text("clear.first.confirm")) {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            activeAlert = .clearSecond
                        }
                    },
                    secondaryButton: .cancel()
                )
            case .clearSecond:
                return Alert(
                    title: Text("clear.second.title"),
                    message: Text("clear.second.message"),
                    primaryButton: .destructive(Text("action.clear")) {
                        viewModel.clearAll {
                            onDataChanged()
                        }
                    },
                    secondaryButton: .cancel()
                )
            case .importSuccess(let message):
                return Alert(
                    title: Text("import.success.title"),
                    message: Text(message),
                    dismissButton: .default(Text("action.ok")) {
                        viewModel.importMessage = nil
                    }
                )
            case .error(let message):
                return Alert(
                    title: Text("error.title"),
                    message: Text(message),
                    dismissButton: .default(Text("action.ok")) {
                        viewModel.errorMessage = nil
                    }
                )
            }
        }
    }
}

private enum ProfileSheet: Identifiable {
    case exporter(ExportedFile)
    case importer

    var id: String {
        switch self {
        case .exporter(let file):
            return "exporter-\(file.id.uuidString)"
        case .importer:
            return "importer"
        }
    }
}

private enum ProfileAlert: Identifiable {
    case clearFirst
    case clearSecond
    case importSuccess(String)
    case error(String)

    var id: String {
        switch self {
        case .clearFirst:
            return "clearFirst"
        case .clearSecond:
            return "clearSecond"
        case .importSuccess(let message):
            return "importSuccess-\(message)"
        case .error(let message):
            return "error-\(message)"
        }
    }
}
