import SwiftUI
import Combine

struct DiaryPageView: View {
    let diary: Diary
    @ObservedObject var dataManager: DataManager
    
    @State private var currentPage: Entry?
    @State private var showEffectsPanel = false
    @State private var showStylePicker = false
    @State private var showPaperPicker = false
    @State private var pageFlipDirection: PageFlipDirection = .none
    @State private var flipProgress: Double = 0
    @State private var showPageJumper = false
    @State private var jumpToPage = ""
    @State private var selectedStyle: HandwritingStyle = .elegant
    @State private var selectedPaper: PaperStyle = .classic
    
    @StateObject private var viewModel: DiaryPageViewModel
    
    init(diary: Diary, dataManager: DataManager) {
        self.diary = diary
        self.dataManager = dataManager
        _viewModel = StateObject(wrappedValue: DiaryPageViewModel(dataManager: dataManager))
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // Left side - Editor
            VStack(spacing: 0) {
                editorHeader
                Divider()
                editorBody
                editorFooter
            }
            .frame(minWidth: 380, idealWidth: 450)
            
            Divider()
            
            // Right side - Preview with page effects
            ZStack {
                Color(nsColor: .controlBackgroundColor)
                
                if let page = currentPage {
                    pagePreview(for: page)
                } else {
                    emptyPageView
                }
            }
            .frame(minWidth: 500)
        }
        .toolbar {
            ToolbarItemGroup(placement: .navigation) {
                Button(action: goBack) {
                    Image(systemName: "chevron.left")
                }
            }
            
            ToolbarItemGroup(placement: .principal) {
                Text(diary.name)
                    .font(.system(size: 16, weight: .medium, design: .serif))
            }
            
            ToolbarItemGroup(placement: .primaryAction) {
                // Style picker
                Button(action: { showStylePicker.toggle() }) {
                    Image(systemName: "pencil.tip")
                }
                .help("Handwriting Style")
                .popover(isPresented: $showStylePicker) {
                    stylePicker
                }
                
                // Paper picker
                Button(action: { showPaperPicker.toggle() }) {
                    Image(systemName: "doc")
                }
                .help("Paper Style")
                .popover(isPresented: $showPaperPicker) {
                    paperPicker
                }
                
                Button(action: { showEffectsPanel.toggle() }) {
                    Image(systemName: "sparkles")
                }
                .help("Page Effects")
            }
        }
        .sheet(isPresented: $showEffectsPanel, onDismiss: {
            // Reload page to refresh effects
            if let page = currentPage {
                viewModel.loadPage(page)
            }
        }) {
            if let page = currentPage {
                PageEffectsSheet(entry: page, dataManager: dataManager)
            }
        }
        .onAppear {
            loadCurrentPage()
            loadStyles()
        }
    }
    
    // MARK: - Style Pickers
    
    private var stylePicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Handwriting Style")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)
            
            Divider()
            
            ScrollView {
                stylePickerContent
            }
            .frame(maxHeight: 300)
        }
        .padding()
        .frame(width: 220)
    }
    
    private var stylePickerContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(HandwritingStyle.allCategories, id: \.0) { categoryPair in
                styleCategorySection(category: categoryPair.0, styles: categoryPair.1)
            }
        }
    }
    
    private func styleCategorySection(category: String, styles: [HandwritingStyle]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(category)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.tertiary)
                .padding(.top, 8)
            
            ForEach(styles, id: \.id) { style in
                styleButton(for: style)
            }
        }
    }
    
    private func styleButton(for style: HandwritingStyle) -> some View {
        Button(action: {
            selectedStyle = style
            applyStyle(style)
        }) {
            HStack {
                Text(style.displayName)
                    .font(.system(size: 13, design: style.fontDesign))
                    .foregroundStyle(.primary)
                
                Spacer()
                
                if selectedStyle.id == style.id {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color.accentColor)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(selectedStyle.id == style.id ? Color.accentColor.opacity(0.1) : Color.clear)
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }
    
    private var paperPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Paper Style")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)
            
            Divider()
            
            ScrollView {
                paperPickerGrid
            }
            .frame(maxHeight: 300)
        }
        .padding()
        .frame(width: 200)
    }
    
    private var paperPickerGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(PaperStyle.defaultPapers, id: \.id) { paper in
                paperButton(for: paper)
            }
        }
    }
    
    private func paperButton(for paper: PaperStyle) -> some View {
        Button(action: {
            selectedPaper = paper
            applyPaper(paper)
        }) {
            paperButtonContent(for: paper)
        }
        .buttonStyle(.plain)
    }
    
    private func paperButtonContent(for paper: PaperStyle) -> some View {
        VStack(spacing: 8) {
            paperPreviewRect(for: paper)
            
            Text(paper.name)
                .font(.system(size: 10))
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
    }
    
    private func paperPreviewRect(for paper: PaperStyle) -> some View {
        let isSelected = selectedPaper.id == paper.id
        return RoundedRectangle(cornerRadius: 4)
            .fill(paper.backgroundColor.color)
            .frame(width: 60, height: 80)
            .overlay(
                VStack(spacing: 4) {
                    ForEach(0..<5, id: \.self) { _ in
                        Rectangle()
                            .fill(paper.lineColor.color.opacity(0.5))
                            .frame(height: 1)
                    }
                }
                .padding(8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(isSelected ? Color.accentColor : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
            )
    }
    
    private func applyStyle(_ style: HandwritingStyle) {
        guard let page = currentPage else { return }
        dataManager.updateEntry(page, styleID: style.id)
        viewModel.updateStyle(style)
        showStylePicker = false
    }
    
    private func applyPaper(_ paper: PaperStyle) {
        guard let page = currentPage else { return }
        dataManager.updateEntry(page, paperStyleID: paper.id)
        viewModel.updatePaper(paper)
        showPaperPicker = false
    }
    
    private func loadStyles() {
        guard let page = currentPage else { return }
        selectedStyle = HandwritingStyle.defaultStyles.first(where: { $0.id == page.styleID }) ?? .elegant
        selectedPaper = PaperStyle.defaultPapers.first(where: { $0.id == page.paperStyleID }) ?? .classic
    }
    
    // MARK: - Views
    
    private var editorHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "calendar")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                Text(currentPage?.createdAt ?? Date(), style: .date)
                    .font(.system(size: 13, design: .serif))
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                // Page indicator
                HStack(spacing: 4) {
                    Text("Page")
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                    
                    Button(action: { showPageJumper = true }) {
                        Text("\(diary.currentPage)")
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundStyle(.primary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.accentColor.opacity(0.1))
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                    .popover(isPresented: $showPageJumper) {
                        pageJumperPopover
                    }
                    
                    Text("of \(diary.pageLimit)")
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                }
            }
            
            TextField("Page Title", text: Binding(
                get: { currentPage?.title ?? "" },
                set: { newTitle in
                    if let page = currentPage {
                        dataManager.updateEntry(page, title: newTitle)
                    }
                }
            ))
            .font(.system(size: 24, weight: .light, design: .serif))
            .textFieldStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 16)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
    }
    
    private var editorBody: some View {
        ZStack(alignment: .topLeading) {
            Color(nsColor: .textBackgroundColor)
            
            TextEditor(text: Binding(
                get: { currentPage?.body ?? "" },
                set: { newBody in
                    if let page = currentPage {
                        dataManager.updateEntry(page, body: newBody)
                        viewModel.textDidChange(newBody, page: page)
                    }
                }
            ))
            .font(.system(size: 17, design: .serif))
            .padding(20)
            .scrollContentBackground(.hidden)
            
            if currentPage?.body.isEmpty ?? true {
                Text("Write on this page...")
                    .font(.system(size: 17, design: .serif))
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 24)
                    .padding(.top, 28)
                    .allowsHitTesting(false)
            }
        }
    }
    
    private var editorFooter: some View {
        HStack(spacing: 16) {
            // Word count
            HStack(spacing: 4) {
                Image(systemName: "text.alignleft")
                    .font(.system(size: 10))
                Text("\(currentPage?.wordCount ?? 0) words")
                    .font(.system(size: 11, design: .monospaced))
            }
            .foregroundStyle(.secondary)
            
            Spacer()
            
            // Page navigation
            HStack(spacing: 12) {
                Button(action: previousPage) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Previous")
                    }
                    .font(.system(size: 12))
                }
                .buttonStyle(.borderless)
                .disabled(diary.currentPage <= 1)
                
                Button(action: nextPage) {
                    HStack(spacing: 4) {
                        Text("Next")
                        Image(systemName: "chevron.right")
                    }
                    .font(.system(size: 12))
                }
                .buttonStyle(.borderless)
                .disabled(diary.currentPage >= diary.pageLimit)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
    }
    
    private func pagePreview(for page: Entry) -> some View {
        VStack(spacing: 0) {
            // Preview header
            HStack {
                Text("Preview")
                    .font(.system(size: 14, weight: .medium, design: .serif))
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                // Effects indicator
                if !page.pageEffects.effects.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(page.pageEffects.effects.prefix(3), id: \.self) { effect in
                            Image(systemName: effect.icon)
                                .font(.system(size: 10))
                                .foregroundStyle(effect.color)
                        }
                        if page.pageEffects.effects.count > 3 {
                            Text("+\(page.pageEffects.effects.count - 3)")
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(6)
                }
                
                Button(action: { showEffectsPanel = true }) {
                    Label("Effects", systemImage: "sparkles")
                        .font(.system(size: 12))
                }
                .buttonStyle(.borderless)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            
            // Page preview with smooth flip animation
            GeometryReader { geometry in
                ZStack {
                    if let image = viewModel.previewImage {
                        Image(nsImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxWidth: geometry.size.width - 48)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 5, y: 5)
                            .rotation3DEffect(
                                .degrees(flipProgress * (pageFlipDirection == .forward ? -45 : 45)),
                                axis: (x: 0, y: 1, z: 0),
                                anchor: pageFlipDirection == .forward ? .trailing : .leading,
                                perspective: 0.3
                            )
                            .scaleEffect(1 - (flipProgress * 0.05))
                            .opacity(1 - (flipProgress * 0.3))
                    } else {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(nsColor: .controlBackgroundColor))
                            .frame(width: geometry.size.width - 48, height: geometry.size.height - 48)
                            .overlay(
                                VStack(spacing: 16) {
                                    Image(systemName: "doc.text")
                                        .font(.system(size: 48))
                                        .foregroundStyle(.tertiary)
                                    Text("Start writing to see preview")
                                        .font(.system(size: 14, design: .serif))
                                        .foregroundStyle(.secondary)
                                }
                            )
                            .shadow(color: .black.opacity(0.1), radius: 6)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }
    
    private var emptyPageView: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("Loading page...")
                .font(.system(size: 14, design: .serif))
                .foregroundStyle(.secondary)
        }
    }
    
    private var pageJumperPopover: some View {
        VStack(spacing: 12) {
            Text("Go to Page")
                .font(.system(size: 14, weight: .medium))
            
            HStack {
                TextField("1", text: $jumpToPage)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 60)
                
                Text("of \(diary.pageLimit)")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            
            Button("Go") {
                if let pageNum = Int(jumpToPage), pageNum >= 1 && pageNum <= Int(diary.pageLimit) {
                    goToPage(pageNum)
                }
                showPageJumper = false
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(width: 180)
    }
    
    // MARK: - Actions
    
    private func loadCurrentPage() {
        currentPage = dataManager.getOrCreatePage(for: diary, pageNumber: Int(diary.currentPage))
        if let page = currentPage {
            viewModel.loadPage(page)
            loadStyles()
        }
    }
    
    private func previousPage() {
        guard flipProgress == 0 else { return }
        
        pageFlipDirection = .backward
        
        // Smooth spring animation for page flip
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7, blendDuration: 0)) {
            flipProgress = 1
        }
        
        // Load new page at midpoint of animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            if let page = dataManager.previousPage(for: diary) {
                currentPage = page
                viewModel.loadPage(page)
                loadStyles()
            }
        }
        
        // Complete animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                flipProgress = 0
            }
            pageFlipDirection = .none
        }
    }
    
    private func nextPage() {
        guard flipProgress == 0 else { return }
        
        pageFlipDirection = .forward
        
        // Smooth spring animation for page flip
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7, blendDuration: 0)) {
            flipProgress = 1
        }
        
        // Load new page at midpoint of animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            if let page = dataManager.nextPage(for: diary) {
                currentPage = page
                viewModel.loadPage(page)
                loadStyles()
            }
        }
        
        // Complete animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                flipProgress = 0
            }
            pageFlipDirection = .none
        }
    }
    
    private func goToPage(_ pageNumber: Int) {
        // Quick fade transition for jump
        withAnimation(.easeInOut(duration: 0.2)) {
            flipProgress = 0.5
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            if let page = dataManager.goToPage(diary: diary, pageNumber: pageNumber) {
                currentPage = page
                viewModel.loadPage(page)
                loadStyles()
            }
            
            withAnimation(.easeOut(duration: 0.2)) {
                flipProgress = 0
            }
        }
    }
    
    private func goBack() {
        // Navigation will handle this
    }
}

enum PageFlipDirection {
    case none, forward, backward
}

// MARK: - ViewModel

@MainActor
class DiaryPageViewModel: ObservableObject {
    @Published var previewImage: NSImage?
    @Published var isRendering = false
    
    private let renderer = HandwritingRenderer()
    private let dataManager: DataManager
    private var currentPage: Entry?
    private var debounceTimer: Timer?
    private var currentStyle: HandwritingStyle = .elegant
    private var currentPaper: PaperStyle = .classic
    
    init(dataManager: DataManager) {
        self.dataManager = dataManager
    }
    
    func loadPage(_ page: Entry) {
        // Refresh the managed object to get latest data from Core Data
        page.managedObjectContext?.refresh(page, mergeChanges: true)
        
        currentPage = page
        currentStyle = HandwritingStyle.defaultStyles.first(where: { $0.id == page.styleID }) ?? .elegant
        currentPaper = PaperStyle.defaultPapers.first(where: { $0.id == page.paperStyleID }) ?? .classic
        updatePreview()
    }
    
    func textDidChange(_ text: String, page: Entry) {
        debounceTimer?.invalidate()
        debounceTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            Task { @MainActor [weak self] in
                self?.updatePreview()
            }
        }
    }
    
    func updateStyle(_ style: HandwritingStyle) {
        currentStyle = style
        updatePreview()
    }
    
    func updatePaper(_ paper: PaperStyle) {
        currentPaper = paper
        updatePreview()
    }
    
    private func updatePreview() {
        guard let page = currentPage else { return }
        
        isRendering = true
        
        let size = CGSize(width: 800, height: 1000)
        
        let image = renderer.render(
            text: page.body,
            style: currentStyle,
            paperStyle: currentPaper,
            size: size,
            date: page.createdAt,
            effects: page.pageEffects
        )
        
        previewImage = image
        isRendering = false
    }
}
