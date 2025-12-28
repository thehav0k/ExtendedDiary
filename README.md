# Inkwell - Elegant Digital Diary

Transform your typed thoughts into beautiful handwritten pages with deep customization.

## Features

✨ **Dual-Pane Editor**: Type on the left, see elegant handwriting preview on the right  
🎨 **6 Handwriting Styles**: Spencerian Script, Copperplate, Palmer Method, Modern Cursive, Architect's Hand, Artistic Script  
📄 **5 Paper Types**: Cotton White, Ruled Paper, Grid Paper, Vintage Parchment, Dot Grid  
🎯 **Real-time Preview**: Updates automatically as you type (300ms debounce)  
📚 **Library & Search**: Organize, search, and manage all your entries  
💾 **Local Storage**: Core Data with automatic saving  
📤 **Export**: PNG (multiple resolutions) and PDF (multi-page) support  
⭐ **Favorites**: Star important entries  

## System Requirements

- macOS 12.0 (Monterey) or later
- Xcode 14.0 or later (for building)

## Getting Started

### 1. Add Files to Xcode Project

The project structure has been created with all necessary Swift files. You need to add them to your Xcode project:

1. **Open Diary.xcodeproj** in Xcode
2. **Add all new files** to the project:
   - Right-click on "Diary" folder in Project Navigator
   - Select "Add Files to Diary..."
   - Navigate to the Diary folder and select:
     - Models folder
     - Views folder (with subfolders)
     - ViewModels folder
     - Services folder (with subfolders)
   - ✅ Check "Copy items if needed"
   - ✅ Check "Create groups"
   - ✅ Select "Diary" target
   - Click "Add"

3. **Verify** all files are added with Diary target membership

### 2. Build and Run

```bash
# In Xcode:
1. Select "Diary" scheme
2. Press Cmd+B to build
3. Press Cmd+R to run

# Or from terminal (if Xcode is installed):
xcodebuild -project Diary.xcodeproj -scheme Diary -configuration Debug build
```

## Project Structure

```
Diary/
├── DiaryApp.swift              # App entry point
├── ContentView.swift           # Main container view
├── Models/
│   ├── Inkwell.xcdatamodeld/  # Core Data model
│   ├── Entry+CoreData*.swift  # Entry entity
│   ├── HandwritingStyle.swift # Style definitions
│   └── PaperStyle.swift       # Paper definitions
├── Views/
│   ├── Editor/
│   │   ├── EditorView.swift          # Dual-pane editor
│   │   └── PreviewPaneView.swift     # Handwriting preview
│   ├── Library/
│   │   └── LibraryView.swift         # Entry list & search
│   └── Settings/
│       └── ExportView.swift          # Export dialog
├── ViewModels/
│   └── EditorViewModel.swift         # Editor state management
└── Services/
    ├── HandwritingEngine/
    │   └── HandwritingRenderer.swift # Text-to-handwriting rendering
    ├── Storage/
    │   ├── PersistenceController.swift # Core Data setup
    │   └── DataManager.swift           # CRUD operations
    └── Export/
        └── ExportService.swift         # PNG/PDF export
```

## Usage

### Creating an Entry

1. Click "New Entry" button (Cmd+N)
2. Type your title and body text
3. Watch the handwriting preview update in real-time

### Customizing Appearance

1. Click "Style" button in editor toolbar
2. Choose from 6 handwriting styles
3. Click "Paper" button to select paper type

### Exporting

1. Select an entry
2. Click "Export" button in toolbar
3. Choose format (PNG or PDF)
4. Select quality/page size
5. Save to desired location

### Searching

- Use search bar in library sidebar
- Searches both titles and content
- Results update as you type

## Architecture

### Data Flow

```
User Input → EditorViewModel → DataManager → Core Data
                ↓
         HandwritingRenderer → Preview Image
```

### Core Technologies

- **SwiftUI**: Modern declarative UI
- **Core Data**: Persistent storage
- **Core Graphics**: Paper textures & handwriting rendering
- **AppKit**: Font rendering (NSFont, NSAttributedString)
- **PDFKit**: PDF export

## Customization

### Adding New Handwriting Styles

Edit `Models/HandwritingStyle.swift`:

```swift
HandwritingStyle(
    id: "your-style-id",
    name: "Your Style Name",
    fontName: "SystemFontName", // Use Font Book to find names
    fontSize: 22,
    lineSpacing: 1.4,
    letterSpacing: 0.2,
    slant: 0,
    inkColor: CodableColor(nsColor: .black),
    category: .modern
)
```

### Adding New Paper Styles

Edit `Models/PaperStyle.swift`:

```swift
PaperStyle(
    id: "your-paper-id",
    name: "Your Paper Name",
    backgroundColor: CodableColor(nsColor: .white),
    lineStyle: .ruled,
    lineColor: CodableColor(nsColor: .lightGray),
    marginLeft: 80,
    marginTop: 60,
    textureIntensity: 0.1
)
```

## Troubleshooting

### Fonts Not Displaying

Some handwriting styles use system fonts that may not be available on all macOS versions:
- Spencerian → Uses "SnellRoundhand"
- Copperplate → Uses "Didot"
- Palmer → Uses "Bradley Hand"
- Modern Cursive → Uses "Apple Chancery"
- Architect → Uses "Avenir Next Condensed"
- Artistic → Uses "Zapfino"

If a font is missing, the renderer will fall back to system font.

### Preview Not Updating

- Check that text is not empty
- Wait for 300ms debounce delay
- Verify HandwritingRenderer is working (check console for errors)

### Export Not Working

- Ensure you've granted file access permissions
- Check that App Sandbox allows file writes
- Verify entry has content

## Roadmap

### Phase 2 (Future)
- [ ] iCloud sync
- [ ] Custom font upload
- [ ] Advanced paper effects (aging, stains, watermarks)
- [ ] Statistics dashboard
- [ ] Writing goals & streaks
- [ ] Tags and categories
- [ ] Mood tracking

### Phase 3 (Advanced)
- [ ] SVG export
- [ ] CoreML handwriting synthesis
- [ ] iOS companion app
- [ ] Collaboration features
- [ ] Template marketplace

## Contributing

This is a personal project, but suggestions are welcome!

## License

Private project - All rights reserved.

## Credits

Created as part of the Inkwell project - "Where thoughts become timeless handwriting"

---

**Version**: 1.0.0 (MVP)  
**Last Updated**: December 28, 2025
