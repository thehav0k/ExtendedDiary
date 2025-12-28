import Foundation
import SwiftUI
import Combine

@MainActor
class EditorViewModel: ObservableObject {
    @Published var currentEntry: Entry?
    @Published var text: String = ""
    @Published var title: String = ""
    @Published var selectedStyle: HandwritingStyle
    @Published var selectedPaper: PaperStyle
    @Published var previewImage: NSImage?
    @Published var isRendering = false
    
    private let renderer = HandwritingRenderer()
    private let dataManager: DataManager
    private var debounceTimer: Timer?
    
    let availableStyles = HandwritingStyle.defaultStyles
    let availablePapers = PaperStyle.defaultPapers
    
    init(dataManager: DataManager) {
        self.dataManager = dataManager
        self.selectedStyle = HandwritingStyle.defaultStyles.first!
        self.selectedPaper = PaperStyle.defaultPapers.first!
    }
    
    func loadEntry(_ entry: Entry) {
        currentEntry = entry
        text = entry.body
        title = entry.title
        
        if let styleID = entry.styleID,
           let style = availableStyles.first(where: { $0.id == styleID }) {
            selectedStyle = style
        }
        
        if let paperID = entry.paperStyleID,
           let paper = availablePapers.first(where: { $0.id == paperID }) {
            selectedPaper = paper
        }
        
        updatePreview()
    }
    
    func textDidChange(_ newText: String) {
        text = newText
        
        // Update entry immediately
        if let entry = currentEntry {
            dataManager.updateEntry(entry, body: newText)
        }
        
        // Debounce preview rendering
        debounceTimer?.invalidate()
        debounceTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            Task { @MainActor [weak self] in
                self?.updatePreview()
            }
        }
    }
    
    func titleDidChange(_ newTitle: String) {
        title = newTitle
        
        if let entry = currentEntry {
            dataManager.updateEntry(entry, title: newTitle)
        }
    }
    
    func styleDidChange(_ style: HandwritingStyle) {
        selectedStyle = style
        currentEntry?.styleID = style.id
        dataManager.persistence.save()
        updatePreview()
    }
    
    func paperDidChange(_ paper: PaperStyle) {
        selectedPaper = paper
        currentEntry?.paperStyleID = paper.id
        dataManager.persistence.save()
        updatePreview()
    }
    
    private func updatePreview() {
        guard !text.isEmpty else {
            previewImage = nil
            return
        }
        
        isRendering = true
        
        // Capture values to avoid concurrency issues
        let textToRender = text
        let styleToRender = selectedStyle
        let paperToRender = selectedPaper
        let dateToRender = currentEntry?.createdAt ?? Date()
        let effectsToRender = currentEntry?.pageEffects ?? .clean
        let size = CGSize(width: 800, height: 1000)
        
        // Render synchronously on main actor (renderer is MainActor-isolated)
        let image = renderer.render(
            text: textToRender,
            style: styleToRender,
            paperStyle: paperToRender,
            size: size,
            date: dateToRender,
            effects: effectsToRender
        )
        
        previewImage = image
        isRendering = false
    }
}
