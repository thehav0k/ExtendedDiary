import Foundation
import CoreData

extension Entry {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Entry> {
        return NSFetchRequest<Entry>(entityName: "Entry")
    }

    @NSManaged public var id: UUID
    @NSManaged public var createdAt: Date
    @NSManaged public var modifiedAt: Date
    @NSManaged public var title: String
    @NSManaged public var body: String
    @NSManaged public var styleID: String?
    @NSManaged public var paperStyleID: String?
    @NSManaged public var tags: [String]?
    @NSManaged public var isFavorite: Bool
    @NSManaged public var wordCount: Int32
    @NSManaged public var diaryID: UUID?
    @NSManaged public var pageNumber: Int16
    @NSManaged public var pageEffectsData: Data?
    
    // Page effects stored as JSON
    var pageEffects: PageEffects {
        get {
            guard let data = pageEffectsData else { return .clean }
            return (try? JSONDecoder().decode(PageEffects.self, from: data)) ?? .clean
        }
        set {
            pageEffectsData = try? JSONEncoder().encode(newValue)
        }
    }
}

extension Entry: Identifiable {
    
}
