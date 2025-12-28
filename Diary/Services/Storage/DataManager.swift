import Foundation
import CoreData
import Combine

@MainActor
class DataManager: ObservableObject {
    let persistence = PersistenceController.shared
    @Published var entries: [Entry] = []
    @Published var diaries: [Diary] = []
    
    init() {
        fetchDiaries()
        fetchEntries()
    }
    
    // MARK: - Diary Management
    
    func fetchDiaries() {
        let request: NSFetchRequest<Diary> = Diary.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Diary.createdAt, ascending: false)]
        
        do {
            diaries = try persistence.container.viewContext.fetch(request)
        } catch {
            print("Failed to fetch diaries: \(error.localizedDescription)")
        }
    }
    
    func createDiary(name: String, color: DiaryColor = .leather, pageCount: DiaryPageCount = .medium) -> Diary {
        let diary = Diary(context: persistence.container.viewContext)
        diary.id = UUID()
        diary.name = name
        diary.createdAt = Date()
        diary.coverColor = color.rawValue
        diary.pageLimit = Int16(pageCount.rawValue)
        diary.currentPage = 1
        diary.styleID = HandwritingStyle.defaultStyles.first?.id
        diary.paperStyleID = PaperStyle.defaultPapers.first?.id
        
        // Create first page
        _ = createPage(for: diary, pageNumber: 1)
        
        saveContext()
        fetchDiaries()
        
        return diary
    }
    
    func deleteDiary(_ diary: Diary) {
        // Get diary ID before any deletion
        let diaryID = diary.id
        
        // Fetch pages using ID directly to avoid accessing the diary object's computed property
        let request: NSFetchRequest<Entry> = Entry.fetchRequest()
        request.predicate = NSPredicate(format: "diaryID == %@", diaryID as CVarArg)
        
        do {
            let pages = try persistence.container.viewContext.fetch(request)
            for page in pages {
                persistence.container.viewContext.delete(page)
            }
        } catch {
            print("Error fetching pages for deletion: \(error)")
        }
        
        // Delete the diary
        persistence.container.viewContext.delete(diary)
        saveContext()
        fetchDiaries()
        fetchEntries()
    }
    
    func updateDiary(_ diary: Diary, name: String? = nil, currentPage: Int? = nil) {
        if let name = name {
            diary.name = name
        }
        if let currentPage = currentPage {
            diary.currentPage = Int16(currentPage)
        }
        saveContext()
        fetchDiaries()
    }
    
    // MARK: - Page Management
    
    func createPage(for diary: Diary, pageNumber: Int) -> Entry? {
        guard pageNumber <= Int(diary.pageLimit) else { return nil }
        
        let entry = Entry(context: persistence.container.viewContext)
        entry.id = UUID()
        entry.diaryID = diary.id
        entry.pageNumber = Int16(pageNumber)
        entry.createdAt = Date()
        entry.modifiedAt = Date()
        entry.title = ""
        entry.body = ""
        entry.isFavorite = false
        entry.wordCount = 0
        entry.styleID = diary.styleID
        entry.paperStyleID = diary.paperStyleID
        
        saveContext()
        fetchEntries()
        
        return entry
    }
    
    func getPage(for diary: Diary, pageNumber: Int) -> Entry? {
        return diary.pages.first(where: { $0.pageNumber == Int16(pageNumber) })
    }
    
    func getOrCreatePage(for diary: Diary, pageNumber: Int) -> Entry? {
        if let existing = getPage(for: diary, pageNumber: pageNumber) {
            return existing
        }
        return createPage(for: diary, pageNumber: pageNumber)
    }
    
    func updatePageEffects(_ entry: Entry, effects: PageEffects) {
        entry.pageEffects = effects
        entry.modifiedAt = Date()
        saveContext()
    }
    
    func nextPage(for diary: Diary) -> Entry? {
        let next = Int(diary.currentPage) + 1
        guard next <= Int(diary.pageLimit) else { return nil }
        
        diary.currentPage = Int16(next)
        saveContext()
        fetchDiaries()
        
        return getOrCreatePage(for: diary, pageNumber: next)
    }
    
    func previousPage(for diary: Diary) -> Entry? {
        let prev = Int(diary.currentPage) - 1
        guard prev >= 1 else { return nil }
        
        diary.currentPage = Int16(prev)
        saveContext()
        fetchDiaries()
        
        return getPage(for: diary, pageNumber: prev)
    }
    
    func goToPage(diary: Diary, pageNumber: Int) -> Entry? {
        guard pageNumber >= 1 && pageNumber <= Int(diary.pageLimit) else { return nil }
        
        diary.currentPage = Int16(pageNumber)
        saveContext()
        fetchDiaries()
        
        return getOrCreatePage(for: diary, pageNumber: pageNumber)
    }
    
    // MARK: - Entry Management (Legacy support)
    
    func fetchEntries() {
        let request: NSFetchRequest<Entry> = Entry.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Entry.modifiedAt, ascending: false)]
        
        do {
            entries = try persistence.container.viewContext.fetch(request)
        } catch {
            print("Failed to fetch entries: \(error.localizedDescription)")
        }
    }
    
    func createEntry() -> Entry {
        let entry = Entry(context: persistence.container.viewContext)
        entry.id = UUID()
        entry.createdAt = Date()
        entry.modifiedAt = Date()
        entry.title = ""
        entry.body = ""
        entry.isFavorite = false
        entry.wordCount = 0
        entry.styleID = HandwritingStyle.defaultStyles.first?.id
        entry.paperStyleID = PaperStyle.defaultPapers.first?.id
        entry.pageNumber = 1
        
        saveContext()
        fetchEntries()
        
        return entry
    }
    
    func updateEntry(_ entry: Entry, title: String? = nil, body: String? = nil, styleID: String? = nil, paperStyleID: String? = nil) {
        if let title = title {
            entry.title = title
        }
        if let body = body {
            entry.body = body
            entry.wordCount = Int32(wordCount(for: body))
        }
        if let styleID = styleID {
            entry.styleID = styleID
        }
        if let paperStyleID = paperStyleID {
            entry.paperStyleID = paperStyleID
        }
        entry.modifiedAt = Date()
        saveContext()
        fetchEntries()
    }
    
    func deleteEntry(_ entry: Entry) {
        persistence.container.viewContext.delete(entry)
        saveContext()
        fetchEntries()
    }
    
    func toggleFavorite(_ entry: Entry) {
        entry.isFavorite.toggle()
        saveContext()
        fetchEntries()
    }
    
    func searchEntries(query: String) -> [Entry] {
        guard !query.isEmpty else { return entries }
        
        return entries.filter { entry in
            entry.title.localizedCaseInsensitiveContains(query) ||
            entry.body.localizedCaseInsensitiveContains(query)
        }
    }
    
    private func wordCount(for text: String) -> Int {
        let words = text.components(separatedBy: .whitespacesAndNewlines)
        return words.filter { !$0.isEmpty }.count
    }
    
    private func saveContext() {
        persistence.save()
    }
    
    func saveChanges() {
        saveContext()
        fetchDiaries()
    }
}
