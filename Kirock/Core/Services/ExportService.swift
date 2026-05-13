import Foundation

enum ExportFormat: String, CaseIterable, Identifiable {
    case csv
    case txt

    var id: String { rawValue }

    var localizedTitle: String {
        switch self {
        case .csv:
            return "CSV"
        case .txt:
            return "TXT"
        }
    }
}

final class ExportService {
    static let shared = ExportService()

    private let statisticsService: StatisticsService
    private let dateFormatter: DateFormatter
    private let timeFormatter: DateFormatter

    init(statisticsService: StatisticsService = .shared) {
        self.statisticsService = statisticsService

        dateFormatter = DateFormatter()
        dateFormatter.calendar = .kirock
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "yyyy-MM-dd"

        timeFormatter = DateFormatter()
        timeFormatter.calendar = .kirock
        timeFormatter.locale = Locale(identifier: "en_US_POSIX")
        timeFormatter.dateFormat = "HH:mm:ss"
    }

    func export(format: ExportFormat, completion: @escaping (Result<URL, Error>) -> Void) {
        statisticsService.allRecords { records in
            do {
                let content = self.render(records: records, format: format)
                let url = try self.write(content: content, format: format)
                completion(.success(url))
            } catch {
                completion(.failure(error))
            }
        }
    }

    private func render(records: [TapRecordItem], format: ExportFormat) -> String {
        let grouped = Dictionary(grouping: records) { record in
            Calendar.kirock.startOfDay(for: record.timestamp)
        }

        switch format {
        case .csv:
            var lines = ["date,time,index"]
            for day in grouped.keys.sorted() {
                let recordsForDay = (grouped[day] ?? []).sorted { $0.timestamp < $1.timestamp }
                for (index, record) in recordsForDay.enumerated() {
                    lines.append("\(dateFormatter.string(from: record.timestamp)),\(timeFormatter.string(from: record.timestamp)),\(index + 1)")
                }
            }
            return lines.joined(separator: "\n")
        case .txt:
            var lines = ["date time index"]
            for day in grouped.keys.sorted() {
                let recordsForDay = (grouped[day] ?? []).sorted { $0.timestamp < $1.timestamp }
                for (index, record) in recordsForDay.enumerated() {
                    lines.append("\(dateFormatter.string(from: record.timestamp)) \(timeFormatter.string(from: record.timestamp)) \(index + 1)")
                }
            }
            return lines.joined(separator: "\n")
        }
    }

    private func write(content: String, format: ExportFormat) throws -> URL {
        let directory = FileManager.default.temporaryDirectory
        let url = directory.appendingPathComponent("kirock-records.\(format.rawValue)")
        try content.write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}
