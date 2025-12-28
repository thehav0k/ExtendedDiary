import Foundation
import CoreData

extension Diary {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Diary> {
        return NSFetchRequest<Diary>(entityName: "Diary")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var createdAt: Date
    @NSManaged public var coverColor: String
    @NSManaged public var pageLimit: Int16
    @NSManaged public var currentPage: Int16
    @NSManaged public var styleID: String?
    @NSManaged public var paperStyleID: String?
    @NSManaged public var isLocked: Bool
    @NSManaged public var pinHash: String?
    
    var pages: [Entry] {
        let context = PersistenceController.shared.container.viewContext
        let request: NSFetchRequest<Entry> = Entry.fetchRequest()
        request.predicate = NSPredicate(format: "diaryID == %@", id as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Entry.pageNumber, ascending: true)]
        
        do {
            return try context.fetch(request)
        } catch {
            return []
        }
    }
    
    var usedPages: Int {
        pages.count
    }
    
    var remainingPages: Int {
        Int(pageLimit) - usedPages
    }
    
    // MARK: - PIN Helpers
    
    func setPin(_ pin: String) {
        // Simple hash for demo - use proper hashing in production
        pinHash = String(pin.hashValue)
        isLocked = true
    }
    
    func verifyPin(_ pin: String) -> Bool {
        guard let storedHash = pinHash else { return false }
        return storedHash == String(pin.hashValue)
    }
    
    func removePin() {
        pinHash = nil
        isLocked = false
    }
}
