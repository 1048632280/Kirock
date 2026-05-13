import Foundation

final class ProfileViewModel: ObservableObject {
    @Published var exportedFile: ExportedFile?
    @Published var errorMessage: String?
    @Published var isExporting = false

    private let exportService: ExportService
    private let statisticsService: StatisticsService

    init(
        exportService: ExportService = .shared,
        statisticsService: StatisticsService = .shared
    ) {
        self.exportService = exportService
        self.statisticsService = statisticsService
    }

    func export(format: ExportFormat) {
        isExporting = true
        exportService.export(format: format) { [weak self] result in
            guard let self else {
                return
            }

            self.isExporting = false
            switch result {
            case .success(let url):
                self.exportedFile = ExportedFile(url: url)
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func clearAll(onComplete: @escaping () -> Void) {
        statisticsService.deleteAll { [weak self] result in
            switch result {
            case .success:
                onComplete()
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
            }
        }
    }
}
