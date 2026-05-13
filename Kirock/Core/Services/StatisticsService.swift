import CoreData
import Foundation

struct StatisticsSummary: Equatable {
    var total: Int = 0
    var today: Int = 0
    var week: Int = 0
    var month: Int = 0
}

struct DayRecordGroup: Identifiable, Equatable {
    let date: Date
    let count: Int

    var id: Date { date }
}

struct TapRecordItem: Identifiable, Equatable {
    let id: UUID
    let timestamp: Date
}

final class StatisticsService {
    static let shared = StatisticsService()

    private let persistenceController: PersistenceController
    private let calendar: Calendar

    init(
        persistenceController: PersistenceController = .shared,
        calendar: Calendar = .kirock
    ) {
        self.persistenceController = persistenceController
        self.calendar = calendar
    }

    func addRecord(at timestamp: Date = Date(), completion: @escaping (Result<Void, Error>) -> Void) {
        persistenceController.container.performBackgroundTask { context in
            context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy

            let record = TapRecord(context: context)
            record.id = UUID()
            record.timestamp = timestamp

            do {
                try context.save()
                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func summary(completion: @escaping (StatisticsSummary) -> Void) {
        let now = Date()
        let today = calendar.dateInterval(of: .day, for: now)
        let week = calendar.weekInterval(containing: now)
        let month = calendar.monthInterval(containing: now)

        persistenceController.container.performBackgroundTask { context in
            let total = self.count(in: nil, context: context)
            let todayCount = self.count(in: today, context: context)
            let weekCount = self.count(in: week, context: context)
            let monthCount = self.count(in: month, context: context)

            let summary = StatisticsSummary(
                total: total,
                today: todayCount,
                week: weekCount,
                month: monthCount
            )

            DispatchQueue.main.async {
                completion(summary)
            }
        }
    }

    func records(on date: Date, completion: @escaping ([TapRecordItem]) -> Void) {
        let interval = calendar.dateInterval(of: .day, for: date)
        fetchRecords(in: interval, completion: completion)
    }

    func records(inMonthContaining date: Date, completion: @escaping ([TapRecordItem]) -> Void) {
        let interval = calendar.monthInterval(containing: date)
        fetchRecords(in: interval, completion: completion)
    }

    func allRecords(completion: @escaping ([TapRecordItem]) -> Void) {
        fetchRecords(in: nil, completion: completion)
    }

    func dayGroups(inMonthContaining date: Date, completion: @escaping ([DayRecordGroup]) -> Void) {
        let interval = calendar.monthInterval(containing: date)

        persistenceController.container.performBackgroundTask { context in
            let request = TapRecord.fetchRequest()
            request.predicate = self.predicate(for: interval)
            request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: true)]

            let records = (try? context.fetch(request)) ?? []
            let counts = Dictionary(grouping: records, by: { self.calendar.startOfDay(for: $0.timestamp) })
                .map { DayRecordGroup(date: $0.key, count: $0.value.count) }
                .sorted { $0.date < $1.date }

            DispatchQueue.main.async {
                completion(counts)
            }
        }
    }

    func delete(recordID: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        persistenceController.container.performBackgroundTask { context in
            let request = TapRecord.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", recordID as CVarArg)
            request.fetchLimit = 1

            do {
                if let record = try context.fetch(request).first {
                    context.delete(record)
                    try context.save()
                }

                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func deleteAll(completion: @escaping (Result<Void, Error>) -> Void) {
        persistenceController.container.performBackgroundTask { context in
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "TapRecord")
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            deleteRequest.resultType = .resultTypeObjectIDs

            do {
                let result = try context.execute(deleteRequest) as? NSBatchDeleteResult
                if let objectIDs = result?.result as? [NSManagedObjectID] {
                    let changes: [AnyHashable: Any] = [NSDeletedObjectsKey: objectIDs]
                    NSManagedObjectContext.mergeChanges(
                        fromRemoteContextSave: changes,
                        into: [self.persistenceController.container.viewContext]
                    )
                }

                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    private func fetchRecords(
        in interval: DateInterval?,
        completion: @escaping ([TapRecordItem]) -> Void
    ) {
        persistenceController.container.performBackgroundTask { context in
            let request = TapRecord.fetchRequest()
            request.predicate = self.predicate(for: interval)
            request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: true)]

            let backgroundRecords = (try? context.fetch(request)) ?? []
            let snapshots = backgroundRecords.map { TapRecordItem(id: $0.id, timestamp: $0.timestamp) }

            DispatchQueue.main.async {
                completion(snapshots)
            }
        }
    }

    private func count(in interval: DateInterval?, context: NSManagedObjectContext) -> Int {
        let request = TapRecord.fetchRequest()
        request.predicate = predicate(for: interval)
        return (try? context.count(for: request)) ?? 0
    }

    private func predicate(for interval: DateInterval?) -> NSPredicate? {
        guard let interval else {
            return nil
        }

        return NSPredicate(
            format: "timestamp >= %@ AND timestamp < %@",
            interval.start as NSDate,
            interval.end as NSDate
        )
    }
}
