import Foundation
import SwiftUI

final class HomeViewModel: ObservableObject {
    @Published var summary = StatisticsSummary()
    @Published var isSaving = false
    @Published var errorMessage: String?
    @Published private var hasTappedThisSession: Bool

    private let statisticsService: StatisticsService

    var isButtonDisabled: Bool {
        hasTappedThisSession || isSaving
    }

    init(statisticsService: StatisticsService = .shared) {
        self.statisticsService = statisticsService
        hasTappedThisSession = SessionStore.hasTapped
    }

    func refresh() {
        statisticsService.summary { [weak self] summary in
            withAnimation(.kirockSoft) {
                self?.summary = summary
            }
        }
    }

    func tap() {
        guard !isButtonDisabled else {
            return
        }

        markTapped(true)
        isSaving = true
        HapticService.impact()

        statisticsService.addRecord { [weak self] result in
            guard let self else {
                return
            }

            self.isSaving = false

            switch result {
            case .success:
                HapticService.success()
                self.refresh()
            case .failure(let error):
                self.errorMessage = error.localizedDescription
                self.markTapped(false)
            }
        }
    }

    private func markTapped(_ value: Bool) {
        hasTappedThisSession = value
        if value {
            SessionStore.markTapped()
        } else {
            SessionStore.reset()
        }
    }
}
