# Inkwell - Setup Instructions

## Quick Start Guide

### Step 1: Add Files to Xcode

Since the files were created outside of Xcode, you need to add them to your project:

1. **Open Xcode**
   ```bash
   open /Users/md.asifkhan/Diary/Diary.xcodeproj
   ```

2. **Add New Files**
   - In Xcode's Project Navigator (left sidebar), right-click on the "Diary" folder
   - Select **"Add Files to Diary..."**
   - Navigate to: `/Users/md.asifkhan/Diary/Diary/`
   - **Select these folders** (Cmd+Click to multi-select):
     - `Models/` (including Inkwell.xcdatamodeld)
     - `Views/`
     - `ViewModels/`
     - `Services/`
     - `Utilities/` (if created)
   
3. **Configure Add Options**
   - ✅ **"Copy items if needed"** (uncheck - files are already in place)
   - ✅ **"Create groups"** (select this, not "Create folder references")
   - ✅ **"Add to targets"** → Check "Diary"
   - Click **"Add"**

4. **Update ContentView.swift and DiaryApp.swift**
   - These files have already been updated
   - Xcode should recognize the changes automatically

### Step 2: Configure Project Settings

1. **Check Deployment Target**
   - Select "Diary" project in Navigator
   - Under "Deployment Info"
   - Ensure "macOS" is set to **12.0** or later

2. **Verify Core Data Model**
   - Click on `Inkwell.xcdatamodeld` in Project Navigator
   - Verify it shows the Entry entity with all attributes

3. **Check Target Membership**
   - For each new Swift file, click it and check the File Inspector (right panel)
   - Ensure "Diary" target is checked

### Step 3: Build the Project

In Xcode:
1. Select **"Diary"** scheme (top left, next to stop button)
2. Press **Cmd+B** to build
3. Wait for compilation (should complete without errors)

### Step 4: Run the App

1. Press **Cmd+R** (or click the Play button)
2. Inkwell should launch!

### Step 5: Test Core Features

1. **Create Entry**: Click "New Entry" button
2. **Type Text**: Enter title and body
3. **View Preview**: See handwriting in right pane (may take 1-2 seconds)
4. **Change Style**: Click "Style" button, select different handwriting
5. **Change Paper**: Click "Paper" button, select different paper type
6. **Export**: Click export button, choose PNG or PDF

---

## File Structure Verification

After adding files, your Xcode Project Navigator should look like:

```
Diary
├── DiaryApp.swift ✅
├── ContentView.swift ✅
├── Assets.xcassets/
├── Models/
│   ├── Inkwell.xcdatamodeld/ ✅
│   ├── Entry+CoreDataClass.swift ✅
│   ├── Entry+CoreDataProperties.swift ✅
│   ├── HandwritingStyle.swift ✅
│   └── PaperStyle.swift ✅
├── Views/
│   ├── Editor/
│   │   ├── EditorView.swift ✅
│   │   └── PreviewPaneView.swift ✅
│   ├── Library/
│   │   └── LibraryView.swift ✅
│   └── Settings/
│       └── ExportView.swift ✅
├── ViewModels/
│   └── EditorViewModel.swift ✅
└── Services/
    ├── HandwritingEngine/
    │   └── HandwritingRenderer.swift ✅
    ├── Storage/
    │   ├── PersistenceController.swift ✅
    │   └── DataManager.swift ✅
    └── Export/
        └── ExportService.swift ✅
```

---

## Common Issues & Solutions

### Issue 1: "No such module 'CoreData'"
**Solution**: 
- Build the project first (Cmd+B)
- Clean build folder (Cmd+Shift+K) then rebuild

### Issue 2: Core Data file not found
**Solution**:
- Ensure `Inkwell.xcdatamodeld` folder is added as a group (not file reference)
- Check target membership in File Inspector
- The contents file should be at: `Inkwell.xcdatamodeld/Inkwell.xcdatamodel/contents`

### Issue 3: Preview not rendering
**Solution**:
- Wait 2-3 seconds after typing (300ms debounce + rendering time)
- Check Console (Cmd+Shift+C) for errors
- Try typing more than a few words (renderer works better with full sentences)

### Issue 4: Handwriting looks like system font
**Solution**:
- This is expected! The styles use macOS built-in fonts
- Fonts like "Snell Roundhand", "Bradley Hand", "Apple Chancery" are cursive
- If you want truly custom handwriting, you'd need to:
  - Add custom .ttf/.otf fonts to project
  - Update `HandwritingStyle.fontName` to match
  - Add fonts to Info.plist under "Fonts provided by application"

### Issue 5: Export button not working
**Solution**:
- Check App Sandbox entitlements:
  - Select project → Target → "Signing & Capabilities"
  - Under "App Sandbox", enable "User Selected File" → "Read/Write"

---

## Next Steps

Once the app is running:

1. **Create multiple entries** to test the library view
2. **Try different handwriting styles** to see variations
3. **Test search functionality** with multiple entries
4. **Export an entry** as PNG and PDF to verify quality
5. **Check favorites** by right-clicking entries in library

---

## Development Tips

### Debugging Preview Issues

Add this to `HandwritingRenderer.swift` render function:

```swift
print("Rendering text with style: \(style.name), length: \(text.count)")
```

### Viewing Core Data

While app is running:
```bash
# Find the SQL file
find ~/Library/Developer/CoreSimulator -name "*.sqlite" -path "*Diary*"

# Open in DB Browser for SQLite (if installed)
```

### Monitoring Performance

In Xcode:
- Product → Profile → Time Profiler
- Run the app and type text
- Watch for slow `render()` calls (should be < 100ms)

---

## Contact / Support

If you encounter issues not covered here, check:
1. Xcode console output (Cmd+Shift+C)
2. Build logs (Cmd+B, then View → Navigators → Reports)
3. File permissions (all files should be readable by Xcode)

---

**Ready to build!** Open Xcode and follow Step 1 above. 🚀
