import CoreData
import Foundation

@objc(TapRecord)
final class TapRecord: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var timestamp: Date
}

extension TapRecord {
    @nonobjc class func fetchRequest() -> NSFetchRequest<TapRecord> {
        NSFetchRequest<TapRecord>(entityName: "TapRecord")
    }
}
