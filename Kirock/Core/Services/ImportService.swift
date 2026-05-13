import Foundation

struct ImportResult: Equatable {
    let imported: Int
    let skipped: Int
}

enum ImportServiceError: LocalizedError {
    case noReadableRecords

    var errorDescription: String? {
        switch self {
        case .noReadableRecords:
            return NSLocalizedString("import.error.empty", comment: "")
        }
    }
}

final class ImportService {
    static let shared = ImportService()

    private let statisticsService: StatisticsService
    private let dateTimeFormatter: DateFormatter

    init(statisticsService: StatisticsService = .shared) {
        self.statisticsService = statisticsService

        dateTimeFormatter = DateFormatter()
        dateTimeFormatter.calendar = .kirock
        dateTimeFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateTimeFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        dateTimeFormatter.isLenient = false
    }

    func importFile(at url: URL, completion: @escaping (Result<ImportResult, Error>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let didAccess = url.startAccessingSecurityScopedResource()
            defer {
                if didAccess {
                    url.stopAccessingSecurityScopedResource()
                }
            }

            do {
                let content = try String(contentsOf: url, encoding: .utf8)
                let timestamps = self.parse(content: content)

                guard !timestamps.isEmpty else {
                    DispatchQueue.main.async {
                        completion(.failure(ImportServiceError.noReadableRecords))
                    }
                    return
                }

                self.statisticsService.addRecords(at: timestamps) { result in
                    switch result {
                    case .success(let counts):
                        completion(.success(ImportResult(imported: counts.inserted, skipped: counts.skipped)))
                    case .failure(let error):
                        completion(.failure(error))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    private func parse(content: String) -> [Date] {
        content
            .components(separatedBy: .newlines)
            .compactMap(parseLine)
    }

    private func parseLine(_ line: String) -> Date? {
        let trimmed = line
            .replacingOccurrences(of: "\u{feff}", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return nil
        }

        let fields: [String]
        if trimmed.contains(",") {
            fields = trimmed
                .split(separator: ",", omittingEmptySubsequences: false)
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        } else {
            fields = trimmed
                .split { $0 == " " || $0 == "\t" }
                .map(String.init)
        }

        guard fields.count >= 2 else {
            return nil
        }

        return dateTimeFormatter.date(from: "\(fields[0]) \(fields[1])")
    }
}
