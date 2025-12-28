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
        // Use a stable hash that persists across app launches
        pinHash = stableHash(pin)
        isLocked = true
    }
    
    func verifyPin(_ pin: String) -> Bool {
        guard let storedHash = pinHash else { return false }
        return storedHash == stableHash(pin)
    }
    
    func removePin() {
        pinHash = nil
        isLocked = false
    }
    
    // Stable hash function that works across app launches
    private func stableHash(_ string: String) -> String {
        var hash: UInt64 = 5381
        for char in string.utf8 {
            hash = ((hash << 5) &+ hash) &+ UInt64(char)
        }
        return String(hash)
    }
}
