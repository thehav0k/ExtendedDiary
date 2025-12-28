import SwiftUI
import UniformTypeIdentifiers

struct ExportView: View {
    let entry: Entry
    let dataManager: DataManager
    
    @Environment(\.dismiss) var dismiss
    @State private var selectedFormat: ExportFormat = .png
    @State private var selectedResolution: ExportResolution = .retina
    @State private var selectedPageSize: ExportPageSize = .a4
    @State private var isExporting = false
    @State private var showDirectoryPicker = false
    @State private var defaultDirectory: String = ""
    
    private let exportService = ExportService()
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Export Entry")
                    .font(.system(size: 20, weight: .semibold, design: .serif))
                Spacer()
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.escape)
            }
            .padding()
            
            Divider()
            
            // Export options
            Form {
                Section {
                    Picker("Format", selection: $selectedFormat) {
                        ForEach(ExportFormat.allCases) { format in
                            Text(format.name).tag(format)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                if selectedFormat == .png {
                    Section("Resolution") {
                        Picker("Quality", selection: $selectedResolution) {
                            Text(ExportResolution.standard.name).tag(ExportResolution.standard)
                            Text(ExportResolution.retina.name).tag(ExportResolution.retina)
                            Text(ExportResolution.print.name).tag(ExportResolution.print)
                        }
                    }
                } else if selectedFormat == .pdf {
                    Section("Page Size") {
                        Picker("Size", selection: $selectedPageSize) {
                            Text(ExportPageSize.a4.name).tag(ExportPageSize.a4)
                            Text(ExportPageSize.usLetter.name).tag(ExportPageSize.usLetter)
                        }
                    }
                }
                
                Section("Entry Info") {
                    HStack {
                        Text("Title:")
                        Text(entry.title.isEmpty ? "Untitled" : entry.title)
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        Text("Words:")
                        Text("\(entry.wordCount)")
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        Text("Date:")
                        Text(entry.modifiedAt, style: .date)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Section("Save Location") {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Default Directory")
                                .font(.system(size: 13))
                            if let dir = exportService.defaultExportDirectory {
                                Text(dir.path)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            } else if let lastDir = exportService.lastExportDirectory {
                                Text("Last used: \(lastDir.lastPathComponent)")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.tertiary)
                            } else {
                                Text("Documents folder")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        
                        Spacer()
                        
                        Button("Choose...") {
                            chooseDefaultDirectory()
                        }
                        .buttonStyle(.bordered)
                        
                        if exportService.defaultExportDirectory != nil {
                            Button {
                                exportService.clearDefaultDirectory()
                                defaultDirectory = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    Toggle("Remember last location", isOn: .constant(true))
                        .font(.system(size: 13))
                        .disabled(true)
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
            
            Divider()
            
            // Export buttons
            HStack {
                // Quick export (if default directory set)
                if exportService.defaultExportDirectory != nil {
                    Button("Quick Export") {
                        quickExportEntry()
                    }
                    .buttonStyle(.bordered)
                    .help("Export directly to default directory")
                }
                
                Spacer()
                
                Button("Export...") {
                    exportEntry()
                }
                .buttonStyle(.borderedProminent)
                .disabled(isExporting)
                .keyboardShortcut(.return)
            }
            .padding()
        }
        .frame(width: 500, height: 480)
        .onAppear {
            loadSavedSettings()
        }
    }
    
    private func loadSavedSettings() {
        // Load last used resolution/page size
        selectedResolution = ExportResolution.fromID(exportService.lastResolution)
        selectedPageSize = ExportPageSize.fromID(exportService.lastPageSize)
        
        if let dir = exportService.defaultExportDirectory {
            defaultDirectory = dir.path
        }
    }
    
    private func chooseDefaultDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.message = "Choose default export directory"
        panel.prompt = "Select"
        
        if panel.runModal() == .OK, let url = panel.url {
            exportService.setDefaultDirectory(url)
            defaultDirectory = url.path
        }
    }
    
    private func quickExportEntry() {
        isExporting = true
        
        let style = HandwritingStyle.defaultStyles.first(where: { $0.id == entry.styleID }) ?? HandwritingStyle.defaultStyles[0]
        let paper = PaperStyle.defaultPapers.first(where: { $0.id == entry.paperStyleID }) ?? PaperStyle.defaultPapers[0]
        
        let filename = (entry.title.isEmpty ? "Untitled" : entry.title)
            .replacingOccurrences(of: " ", with: "_")
            .replacingOccurrences(of: "/", with: "-") + "_" + 
            entry.modifiedAt.formatted(date: .numeric, time: .omitted).replacingOccurrences(of: "/", with: "-")
        
        switch selectedFormat {
        case .png:
            if let image = exportService.exportAsPNG(entry: entry, style: style, paper: paper, resolution: selectedResolution) {
                let success = exportService.quickExportImage(image: image, filename: filename)
                if success {
                    dismiss()
                }
            }
        case .pdf:
            if let pdfData = exportService.exportAsPDF(entry: entry, style: style, paper: paper, pageSize: selectedPageSize) {
                let success = exportService.quickExportPDF(data: pdfData, filename: filename)
                if success {
                    dismiss()
                }
            }
        }
        
        isExporting = false
    }
    
    private func exportEntry() {
        isExporting = true
        
        // Get style and paper
        let style = HandwritingStyle.defaultStyles.first(where: { $0.id == entry.styleID }) ?? HandwritingStyle.defaultStyles[0]
        let paper = PaperStyle.defaultPapers.first(where: { $0.id == entry.paperStyleID }) ?? PaperStyle.defaultPapers[0]
        
        let filename = (entry.title.isEmpty ? "Untitled" : entry.title)
            .replacingOccurrences(of: " ", with: "_")
            .replacingOccurrences(of: "/", with: "-") + "_" + 
            entry.modifiedAt.formatted(date: .numeric, time: .omitted).replacingOccurrences(of: "/", with: "-")
        
        // Capture values for the async task
        let entryToExport = entry
        let resolution = selectedResolution
        let pageSize = selectedPageSize
        let format = selectedFormat
        let service = exportService
        
        Task {
            switch format {
            case .png:
                let image = service.exportAsPNG(entry: entryToExport, style: style, paper: paper, resolution: resolution)
                await MainActor.run {
                    if let image = image {
                        service.saveImage(image: image, filename: filename)
                        dismiss()
                    }
                    isExporting = false
                }
                
            case .pdf:
                let pdfData = service.exportAsPDF(entry: entryToExport, style: style, paper: paper, pageSize: pageSize)
                await MainActor.run {
                    if let pdfData = pdfData {
                        service.saveFile(data: pdfData, filename: filename, fileType: "pdf")
                        dismiss()
                    }
                    isExporting = false
                }
            }
        }
    }
}

enum ExportFormat: String, CaseIterable, Identifiable {
    case png = "PNG"
    case pdf = "PDF"
    
    var id: String { rawValue }
    
    var name: String {
        switch self {
        case .png: return "PNG Image"
        case .pdf: return "PDF Document"
        }
    }
}
