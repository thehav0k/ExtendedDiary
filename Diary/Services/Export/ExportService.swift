import AppKit
import PDFKit
import UniformTypeIdentifiers

class ExportService {
    private let renderer = HandwritingRenderer()
    
    // UserDefaults keys for export preferences
    private static let lastExportDirectoryKey = "lastExportDirectory"
    private static let defaultExportDirectoryKey = "defaultExportDirectory"
    private static let lastResolutionKey = "lastExportResolution"
    private static let lastPageSizeKey = "lastExportPageSize"
    
    // MARK: - Export Preferences
    
    var lastExportDirectory: URL? {
        get {
            if let path = UserDefaults.standard.string(forKey: Self.lastExportDirectoryKey) {
                return URL(fileURLWithPath: path)
            }
            return nil
        }
        set {
            UserDefaults.standard.set(newValue?.path, forKey: Self.lastExportDirectoryKey)
        }
    }
    
    var defaultExportDirectory: URL? {
        get {
            if let path = UserDefaults.standard.string(forKey: Self.defaultExportDirectoryKey) {
                return URL(fileURLWithPath: path)
            }
            return nil
        }
        set {
            UserDefaults.standard.set(newValue?.path, forKey: Self.defaultExportDirectoryKey)
        }
    }
    
    var lastResolution: String {
        get { UserDefaults.standard.string(forKey: Self.lastResolutionKey) ?? "standard" }
        set { UserDefaults.standard.set(newValue, forKey: Self.lastResolutionKey) }
    }
    
    var lastPageSize: String {
        get { UserDefaults.standard.string(forKey: Self.lastPageSizeKey) ?? "a4" }
        set { UserDefaults.standard.set(newValue, forKey: Self.lastPageSizeKey) }
    }
    
    func setDefaultDirectory(_ url: URL) {
        defaultExportDirectory = url
    }
    
    func clearDefaultDirectory() {
        defaultExportDirectory = nil
    }
    
    // Export entry as PNG
    func exportAsPNG(entry: Entry, style: HandwritingStyle, paper: PaperStyle, resolution: ExportResolution) -> NSImage? {
        lastResolution = resolution.id
        let size = resolution.size
        return renderer.render(text: entry.body, style: style, paperStyle: paper, size: size, date: entry.createdAt, effects: entry.pageEffects)
    }
    
    // Export entry as PDF
    func exportAsPDF(entry: Entry, style: HandwritingStyle, paper: PaperStyle, pageSize: ExportPageSize) -> Data? {
        lastPageSize = pageSize.id
        let pdfData = NSMutableData()
        
        guard let consumer = CGDataConsumer(data: pdfData),
              let pdfContext = CGContext(consumer: consumer, mediaBox: nil, nil) else {
            return nil
        }
        
        // Split text into pages
        let pages = splitTextIntoPages(text: entry.body, style: style, paper: paper, pageSize: pageSize)
        
        for (_, pageText) in pages.enumerated() {
            var mediaBox = pageSize.rect
            pdfContext.beginPage(mediaBox: &mediaBox)
            
            // Render page
            let image = renderer.render(text: pageText, style: style, paperStyle: paper, size: pageSize.rect.size, date: entry.createdAt, effects: entry.pageEffects)
            
            if let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) {
                pdfContext.draw(cgImage, in: pageSize.rect)
            }
            
            pdfContext.endPage()
        }
        
        pdfContext.closePDF()
        
        return pdfData as Data
    }
    
    // Split text into pages based on character count estimation
    private func splitTextIntoPages(text: String, style: HandwritingStyle, paper: PaperStyle, pageSize: ExportPageSize) -> [String] {
        // Estimate characters per page based on font size and page dimensions
        let availableHeight = pageSize.rect.height - paper.marginTop - 40
        let lineHeight = style.fontSize * (1.0 + style.lineSpacing * 0.3)
        let linesPerPage = Int(availableHeight / lineHeight)
        let charsPerLine = Int((pageSize.rect.width - paper.marginLeft - 60) / (style.fontSize * 0.5))
        let charsPerPage = linesPerPage * charsPerLine
        
        var pages: [String] = []
        var currentPage = ""
        var charCount = 0
        
        let words = text.components(separatedBy: .whitespacesAndNewlines)
        
        for word in words {
            if charCount + word.count > charsPerPage && !currentPage.isEmpty {
                pages.append(currentPage.trimmingCharacters(in: .whitespacesAndNewlines))
                currentPage = ""
                charCount = 0
            }
            currentPage += word + " "
            charCount += word.count + 1
        }
        
        if !currentPage.isEmpty {
            pages.append(currentPage.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        
        return pages.isEmpty ? [text] : pages
    }
    
    // Save file with picker - remembers last directory
    func saveFile(data: Data, filename: String, fileType: String, completion: ((Bool) -> Void)? = nil) {
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.init(filenameExtension: fileType)!]
        savePanel.nameFieldStringValue = filename
        savePanel.canCreateDirectories = true
        savePanel.isExtensionHidden = false
        savePanel.title = "Export \(fileType.uppercased())"
        savePanel.message = "Choose where to save your exported file"
        
        // Set directory preference
        if let defaultDir = defaultExportDirectory, FileManager.default.fileExists(atPath: defaultDir.path) {
            savePanel.directoryURL = defaultDir
        } else if let lastDir = lastExportDirectory, FileManager.default.fileExists(atPath: lastDir.path) {
            savePanel.directoryURL = lastDir
        } else {
            // Default to Documents folder
            savePanel.directoryURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        }
        
        savePanel.begin { [weak self] response in
            if response == .OK, let url = savePanel.url {
                // Remember the directory
                self?.lastExportDirectory = url.deletingLastPathComponent()
                
                do {
                    try data.write(to: url)
                    completion?(true)
                } catch {
                    print("Failed to save file: \(error.localizedDescription)")
                    completion?(false)
                }
            } else {
                completion?(false)
            }
        }
    }
    
    func saveImage(image: NSImage, filename: String, completion: ((Bool) -> Void)? = nil) {
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.png]
        savePanel.nameFieldStringValue = filename
        savePanel.canCreateDirectories = true
        savePanel.isExtensionHidden = false
        savePanel.title = "Export Image"
        savePanel.message = "Choose where to save your exported image"
        
        // Set directory preference
        if let defaultDir = defaultExportDirectory, FileManager.default.fileExists(atPath: defaultDir.path) {
            savePanel.directoryURL = defaultDir
        } else if let lastDir = lastExportDirectory, FileManager.default.fileExists(atPath: lastDir.path) {
            savePanel.directoryURL = lastDir
        } else {
            savePanel.directoryURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        }
        
        savePanel.begin { [weak self] response in
            if response == .OK, let url = savePanel.url {
                // Remember the directory
                self?.lastExportDirectory = url.deletingLastPathComponent()
                
                if let data = image.tiffRepresentation,
                   let bitmap = NSBitmapImageRep(data: data),
                   let pngData = bitmap.representation(using: .png, properties: [:]) {
                    do {
                        try pngData.write(to: url)
                        completion?(true)
                    } catch {
                        print("Failed to save image: \(error.localizedDescription)")
                        completion?(false)
                    }
                } else {
                    completion?(false)
                }
            } else {
                completion?(false)
            }
        }
    }
    
    // Quick export to default directory (no dialog)
    func quickExportImage(image: NSImage, filename: String) -> Bool {
        guard let dir = defaultExportDirectory ?? lastExportDirectory else {
            return false
        }
        
        let url = dir.appendingPathComponent(filename).appendingPathExtension("png")
        
        guard let data = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: data),
              let pngData = bitmap.representation(using: .png, properties: [:]) else {
            return false
        }
        
        do {
            try pngData.write(to: url)
            return true
        } catch {
            print("Quick export failed: \(error.localizedDescription)")
            return false
        }
    }
    
    func quickExportPDF(data: Data, filename: String) -> Bool {
        guard let dir = defaultExportDirectory ?? lastExportDirectory else {
            return false
        }
        
        let url = dir.appendingPathComponent(filename).appendingPathExtension("pdf")
        
        do {
            try data.write(to: url)
            return true
        } catch {
            print("Quick export failed: \(error.localizedDescription)")
            return false
        }
    }
}

enum ExportResolution: Hashable {
    case standard
    case retina
    case print
    case custom(CGSize)
    
    var size: CGSize {
        switch self {
        case .standard:
            return CGSize(width: 800, height: 1000)
        case .retina:
            return CGSize(width: 1600, height: 2000)
        case .print:
            return CGSize(width: 2480, height: 3508) // A4 at 300 DPI
        case .custom(let size):
            return size
        }
    }
    
    var name: String {
        switch self {
        case .standard: return "Standard (800×1000)"
        case .retina: return "Retina (1600×2000)"
        case .print: return "Print Quality (A4, 300 DPI)"
        case .custom: return "Custom"
        }
    }
    
    var id: String {
        switch self {
        case .standard: return "standard"
        case .retina: return "retina"
        case .print: return "print"
        case .custom: return "custom"
        }
    }
    
    static func fromID(_ id: String) -> ExportResolution {
        switch id {
        case "retina": return .retina
        case "print": return .print
        default: return .standard
        }
    }
}

enum ExportPageSize {
    case a4
    case usLetter
    
    var rect: CGRect {
        switch self {
        case .a4:
            return CGRect(x: 0, y: 0, width: 595, height: 842) // A4 in points
        case .usLetter:
            return CGRect(x: 0, y: 0, width: 612, height: 792) // US Letter in points
        }
    }
    
    var name: String {
        switch self {
        case .a4: return "A4"
        case .usLetter: return "US Letter"
        }
    }
    
    var id: String {
        switch self {
        case .a4: return "a4"
        case .usLetter: return "usLetter"
        }
    }
    
    static func fromID(_ id: String) -> ExportPageSize {
        switch id {
        case "usLetter": return .usLetter
        default: return .a4
        }
    }
}
