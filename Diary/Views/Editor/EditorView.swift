import SwiftUI

struct EditorView: View {
    @ObservedObject var viewModel: EditorViewModel
    @State private var showStylePicker = false
    @State private var showPaperPicker = false
    
    var body: some View {
        HSplitView {
            // Left: Text Editor
            VStack(spacing: 0) {
                // Date and title header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "calendar")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                        Text(viewModel.currentEntry?.createdAt ?? Date(), style: .date)
                            .font(.system(size: 13, design: .serif))
                            .foregroundStyle(.secondary)
                        
                        Spacer()
                        
                        if let entry = viewModel.currentEntry {
                            HStack(spacing: 12) {
                                HStack(spacing: 4) {
                                    Image(systemName: "clock")
                                        .font(.system(size: 10))
                                    Text(entry.createdAt, style: .time)
                                        .font(.system(size: 11, design: .serif))
                                }
                                .foregroundStyle(.tertiary)
                                
                                HStack(spacing: 4) {
                                    Image(systemName: "text.word.spacing")
                                        .font(.system(size: 10))
                                    Text("\(entry.wordCount)")
                                        .font(.system(size: 11, design: .monospaced))
                                }
                                .foregroundStyle(.tertiary)
                            }
                        }
                    }
                    
                    TextField("Untitled Entry", text: $viewModel.title)
                        .font(.system(size: 28, weight: .light, design: .serif))
                        .textFieldStyle(.plain)
                        .onChange(of: viewModel.title) { _, newValue in
                            viewModel.titleDidChange(newValue)
                        }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 16)
                .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
                
                Divider()
                
                // Body editor with parchment feel
                ZStack(alignment: .topLeading) {
                    Color(nsColor: .textBackgroundColor)
                    
                    TextEditor(text: $viewModel.text)
                        .font(.system(size: 18, design: .serif))
                        .padding(24)
                        .scrollContentBackground(.hidden)
                        .onChange(of: viewModel.text) { _, newValue in
                            viewModel.textDidChange(newValue)
                        }
                    
                    if viewModel.text.isEmpty {
                        Text("Begin writing your thoughts...")
                            .font(.system(size: 18, design: .serif))
                            .foregroundStyle(.tertiary)
                            .padding(.horizontal, 28)
                            .padding(.top, 32)
                            .allowsHitTesting(false)
                    }
                }
                
                // Elegant toolbar
                HStack(spacing: 16) {
                    HStack(spacing: 6) {
                        Image(systemName: "text.alignleft")
                            .font(.system(size: 11))
                        Text("\(wordCount(viewModel.text)) words")
                            .font(.system(size: 12, design: .monospaced))
                    }
                    .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    Button(action: { showStylePicker.toggle() }) {
                        HStack(spacing: 6) {
                            Image(systemName: "pencil.tip.crop.circle")
                                .font(.system(size: 14))
                            Text(viewModel.selectedStyle.name)
                                .font(.system(size: 12, design: .serif))
                        }
                    }
                    .buttonStyle(.borderless)
                    .popover(isPresented: $showStylePicker) {
                        StylePickerView(
                            styles: viewModel.availableStyles,
                            selectedStyle: $viewModel.selectedStyle
                        )
                    }
                    
                    Button(action: { showPaperPicker.toggle() }) {
                        HStack(spacing: 6) {
                            Image(systemName: "doc.richtext")
                                .font(.system(size: 14))
                            Text(viewModel.selectedPaper.name)
                                .font(.system(size: 12, design: .serif))
                        }
                    }
                    .buttonStyle(.borderless)
                    .popover(isPresented: $showPaperPicker) {
                        PaperPickerView(
                            papers: viewModel.availablePapers,
                            selectedPaper: $viewModel.selectedPaper
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
            }
            .frame(minWidth: 400)
            .onChange(of: viewModel.selectedStyle) { _, newStyle in
                viewModel.styleDidChange(newStyle)
            }
            .onChange(of: viewModel.selectedPaper) { _, newPaper in
                viewModel.paperDidChange(newPaper)
            }
            
            // Right: Preview
            PreviewPaneView(viewModel: viewModel)
                .frame(minWidth: 400)
        }
    }
    
    private func wordCount(_ text: String) -> Int {
        let words = text.components(separatedBy: .whitespacesAndNewlines)
        return words.filter { !$0.isEmpty }.count
    }
}

struct StylePickerView: View {
    let styles: [HandwritingStyle]
    @Binding var selectedStyle: HandwritingStyle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Handwriting Style")
                .font(.system(size: 16, weight: .semibold, design: .serif))
                .padding(.horizontal)
                .padding(.top)
            
            ForEach(HandwritingStyle.StyleCategory.allCases, id: \.self) { category in
                VStack(alignment: .leading, spacing: 8) {
                    Text(category.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                    
                    ForEach(styles.filter { $0.category == category }) { style in
                        Button(action: { selectedStyle = style }) {
                            HStack {
                                Text(style.name)
                                    .font(.custom(style.fontName, size: 16))
                                Spacer()
                                if selectedStyle.id == style.id {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.blue)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                        .background(selectedStyle.id == style.id ? Color.blue.opacity(0.1) : Color.clear)
                    }
                }
            }
        }
        .frame(width: 300)
        .padding(.bottom)
    }
}

struct PaperPickerView: View {
    let papers: [PaperStyle]
    @Binding var selectedPaper: PaperStyle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Paper Style")
                .font(.system(size: 16, weight: .semibold, design: .serif))
                .padding(.horizontal)
                .padding(.top)
            
            ForEach(papers) { paper in
                Button(action: { selectedPaper = paper }) {
                    HStack {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(nsColor: paper.backgroundColor.nsColor))
                            .frame(width: 40, height: 40)
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(paper.name)
                                .font(.system(size: 14))
                            Text(paper.lineStyle.rawValue)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        if selectedPaper.id == paper.id {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.blue)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(selectedPaper.id == paper.id ? Color.blue.opacity(0.1) : Color.clear)
            }
        }
        .frame(width: 300)
        .padding(.bottom)
    }
}
