//
//  ContentView.swift
//  Diary
//
//  Created by Md. Asif Khan on 28/12/25.
//

import SwiftUI

enum AppMode: String, CaseIterable {
    case diaries = "Diaries"
    case entries = "Entries"
}

struct ContentView: View {
    @StateObject private var dataManager = DataManager()
    @State private var selectedEntry: Entry?
    @State private var showingExportSheet = false
    @State private var appMode: AppMode = .diaries
    @AppStorage("preferredColorScheme") private var preferredColorScheme: ColorSchemeMode = .system
    
    var body: some View {
        Group {
            if appMode == .diaries {
                // Diary Simulation Mode
                DiaryHomeView(dataManager: dataManager, appMode: $appMode)
            } else {
                // Legacy Entry Mode
                NavigationSplitView {
                    VStack(spacing: 0) {
                        // Header with mode switcher
                        HStack {
                            Button(action: { appMode = .diaries }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "chevron.left")
                                    Text("Diaries")
                                }
                                .font(.system(size: 13))
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(.secondary)
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                        
                        Divider()
                        
                        LibraryView(dataManager: dataManager, selectedEntry: $selectedEntry)
                    }
                } detail: {
                    if let entry = selectedEntry {
                        EditorContainerView(entry: entry, dataManager: dataManager)
                    } else {
                        EmptyStateView(onCreateEntry: {
                            selectedEntry = dataManager.createEntry()
                        })
                    }
                }
                .navigationTitle("")
                .toolbar {
                    ToolbarItemGroup(placement: .automatic) {
                        // Theme switcher
                        Menu {
                            ForEach(ColorSchemeMode.allCases, id: \.self) { mode in
                                Button(action: { preferredColorScheme = mode }) {
                                    HStack {
                                        Text(mode.displayName)
                                        if preferredColorScheme == mode {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            Label("Theme", systemImage: preferredColorScheme.iconName)
                        }
                        .help("Change theme")
                        
                        Button(action: {
                            selectedEntry = dataManager.createEntry()
                        }) {
                            Label("New Entry", systemImage: "square.and.pencil")
                        }
                        .help("Create new entry")
                        
                        if selectedEntry != nil {
                            Button(action: {
                                showingExportSheet = true
                            }) {
                                Label("Export", systemImage: "square.and.arrow.up")
                            }
                            .help("Export entry")
                        }
                    }
                }
                .sheet(isPresented: $showingExportSheet) {
                    if let entry = selectedEntry {
                        ExportView(entry: entry, dataManager: dataManager)
                    }
                }
            }
        }
        .preferredColorScheme(preferredColorScheme.colorScheme)
    }
}

// MARK: - Diary Home View

struct DiaryHomeView: View {
    @ObservedObject var dataManager: DataManager
    @Binding var appMode: AppMode
    @State private var showNewDiarySheet = false
    @State private var selectedDiary: Diary?
    @State private var hoverDiary: Diary?
    @State private var diaryToUnlock: Diary?
    @State private var showPinEntry = false
    @State private var showSetPinSheet = false
    @State private var showRemovePinSheet = false
    @State private var pinEntryDiary: Diary?
    @AppStorage("preferredColorScheme") private var preferredColorScheme: ColorSchemeMode = .system
    
    let columns = [
        GridItem(.adaptive(minimum: 180, maximum: 220), spacing: 24)
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    // Header
                    headerView
                    
                    if dataManager.diaries.isEmpty {
                        emptyStateView
                    } else {
                        diaryGridView
                    }
                    
                    // Quick access to legacy entries
                    if !dataManager.entries.filter({ $0.diaryID == nil }).isEmpty {
                        legacyEntriesSection
                    }
                    
                    Spacer(minLength: 40)
                }
            }
            .background(Color(nsColor: .windowBackgroundColor))
            .navigationDestination(item: $selectedDiary) { diary in
                DiaryPageView(diary: diary, dataManager: dataManager)
            }
            .toolbar {
                ToolbarItemGroup(placement: .automatic) {
                    Menu {
                        ForEach(ColorSchemeMode.allCases, id: \.self) { mode in
                            Button(action: { preferredColorScheme = mode }) {
                                HStack {
                                    Text(mode.displayName)
                                    if preferredColorScheme == mode {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        Label("Theme", systemImage: preferredColorScheme.iconName)
                    }
                }
            }
        }
        .sheet(isPresented: $showNewDiarySheet) {
            NewDiarySheet(dataManager: dataManager)
        }
        .sheet(isPresented: $showPinEntry) {
            if let diary = pinEntryDiary {
                PinEntrySheet(diary: diary, onSuccess: {
                    showPinEntry = false
                    selectedDiary = diary
                })
            }
        }
        .sheet(isPresented: $showSetPinSheet) {
            if let diary = pinEntryDiary {
                SetPinSheet(diary: diary, dataManager: dataManager)
            }
        }
        .sheet(isPresented: $showRemovePinSheet) {
            if let diary = pinEntryDiary {
                RemovePinSheet(diary: diary, dataManager: dataManager)
            }
        }
    }
    
    private func openDiary(_ diary: Diary) {
        if diary.isLocked && diary.pinHash != nil {
            pinEntryDiary = diary
            showPinEntry = true
        } else {
            selectedDiary = diary
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("My Diaries")
                    .font(.system(size: 34, weight: .light, design: .serif))
                Text("\(dataManager.diaries.count) \(dataManager.diaries.count == 1 ? "diary" : "diaries")")
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Button(action: { showNewDiarySheet = true }) {
                Label("New Diary", systemImage: "plus.circle.fill")
                    .font(.system(size: 14, weight: .medium))
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.horizontal, 32)
        .padding(.top, 24)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 64))
                .foregroundStyle(.secondary.opacity(0.5))
            
            VStack(spacing: 8) {
                Text("No Diaries Yet")
                    .font(.system(size: 24, weight: .light, design: .serif))
                Text("Create your first diary to start writing")
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(.secondary)
            }
            
            Button(action: { showNewDiarySheet = true }) {
                Label("Create Diary", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }
    
    private var diaryGridView: some View {
        LazyVGrid(columns: columns, spacing: 24) {
            ForEach(dataManager.diaries, id: \.id) { diary in
                DiaryBookView(diary: diary, isHovered: hoverDiary == diary)
                    .onTapGesture {
                        openDiary(diary)
                    }
                    .onHover { hovering in
                        withAnimation(.easeInOut(duration: 0.2)) {
                            hoverDiary = hovering ? diary : nil
                        }
                    }
                    .contextMenu {
                        if diary.isLocked {
                            Button {
                                pinEntryDiary = diary
                                showRemovePinSheet = true
                            } label: {
                                Label("Remove PIN", systemImage: "lock.open")
                            }
                        } else {
                            Button {
                                pinEntryDiary = diary
                                showSetPinSheet = true
                            } label: {
                                Label("Set PIN", systemImage: "lock")
                            }
                        }
                        
                        Divider()
                        
                        Button(role: .destructive) {
                            // Clear any references before deleting
                            if selectedDiary == diary {
                                selectedDiary = nil
                            }
                            if hoverDiary == diary {
                                hoverDiary = nil
                            }
                            if pinEntryDiary == diary {
                                pinEntryDiary = nil
                            }
                            dataManager.deleteDiary(diary)
                        } label: {
                            Label("Delete Diary", systemImage: "trash")
                        }
                    }
            }
        }
        .padding(.horizontal, 32)
    }
    
    private var legacyEntriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
                .padding(.horizontal, 32)
            
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Standalone Entries")
                        .font(.system(size: 16, weight: .medium, design: .serif))
                    Text("Entries not in a diary")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Button(action: { appMode = .entries }) {
                    Text("View All")
                        .font(.system(size: 13))
                }
                .buttonStyle(.borderless)
            }
            .padding(.horizontal, 32)
        }
        .padding(.top, 24)
    }
}

enum ColorSchemeMode: String, CaseIterable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    
    var displayName: String { rawValue }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
    
    var iconName: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max"
        case .dark: return "moon.fill"
        }
    }
}

struct EditorContainerView: View {
    let entry: Entry
    let dataManager: DataManager
    @StateObject private var viewModel: EditorViewModel
    
    init(entry: Entry, dataManager: DataManager) {
        self.entry = entry
        self.dataManager = dataManager
        _viewModel = StateObject(wrappedValue: EditorViewModel(dataManager: dataManager))
    }
    
    var body: some View {
        EditorView(viewModel: viewModel)
            .onAppear {
                viewModel.loadEntry(entry)
            }
    }
}

struct EmptyStateView: View {
    let onCreateEntry: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "book.pages")
                .font(.system(size: 80))
                .foregroundStyle(.secondary.opacity(0.5))
            
            VStack(spacing: 8) {
                Text("Welcome to Inkwell")
                    .font(.system(size: 28, weight: .light, design: .serif))
                
                Text("Transform your thoughts into elegant handwriting")
                    .font(.system(size: 16, design: .serif))
                    .foregroundStyle(.secondary)
            }
            
            Button(action: onCreateEntry) {
                Label("Create Your First Entry", systemImage: "square.and.pencil")
                    .font(.system(size: 16, design: .serif))
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .textBackgroundColor))
    }
}

// MARK: - PIN Entry Sheet

struct PinEntrySheet: View {
    let diary: Diary
    let onSuccess: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var pin = ""
    @State private var showError = false
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            // Lock icon
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "lock.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(Color.accentColor)
            }
            
            VStack(spacing: 8) {
                Text("Diary Locked")
                    .font(.system(size: 20, weight: .semibold, design: .serif))
                
                Text("Enter PIN to access \"\(diary.name)\"")
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(.secondary)
            }
            
            // PIN entry
            SecureField("Enter PIN", text: $pin)
                .textFieldStyle(.roundedBorder)
                .frame(width: 150)
                .multilineTextAlignment(.center)
                .focused($isFocused)
                .onSubmit {
                    verifyPin()
                }
            
            if showError {
                Text("Incorrect PIN")
                    .font(.system(size: 12))
                    .foregroundStyle(.red)
            }
            
            HStack(spacing: 16) {
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(.bordered)
                
                Button("Unlock") {
                    verifyPin()
                }
                .buttonStyle(.borderedProminent)
                .disabled(pin.isEmpty)
            }
        }
        .padding(32)
        .frame(width: 300)
        .onAppear {
            isFocused = true
        }
    }
    
    private func verifyPin() {
        if diary.verifyPin(pin) {
            onSuccess()
        } else {
            showError = true
            pin = ""
        }
    }
}

// MARK: - Set PIN Sheet

struct SetPinSheet: View {
    let diary: Diary
    @ObservedObject var dataManager: DataManager
    
    @Environment(\.dismiss) private var dismiss
    @State private var pin = ""
    @State private var confirmPin = ""
    @State private var showError = false
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            // Lock icon
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "lock.badge.plus")
                    .font(.system(size: 32))
                    .foregroundStyle(.green)
            }
            
            VStack(spacing: 8) {
                Text("Set Privacy PIN")
                    .font(.system(size: 20, weight: .semibold, design: .serif))
                
                Text("Protect \"\(diary.name)\" with a PIN")
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(.secondary)
            }
            
            VStack(spacing: 12) {
                SecureField("Enter PIN", text: $pin)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 180)
                    .focused($isFocused)
                
                SecureField("Confirm PIN", text: $confirmPin)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 180)
            }
            
            if showError {
                Text("PINs don't match")
                    .font(.system(size: 12))
                    .foregroundStyle(.red)
            }
            
            Text("PIN should be 4-8 characters")
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)
            
            HStack(spacing: 16) {
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(.bordered)
                
                Button("Set PIN") {
                    setPin()
                }
                .buttonStyle(.borderedProminent)
                .disabled(pin.count < 4 || pin.count > 8 || confirmPin.isEmpty)
            }
        }
        .padding(32)
        .frame(width: 320)
        .onAppear {
            isFocused = true
        }
    }
    
    private func setPin() {
        guard pin == confirmPin else {
            showError = true
            return
        }
        
        diary.setPin(pin)
        dataManager.saveChanges()
        dismiss()
    }
}

// MARK: - Remove PIN Sheet (requires verification)

struct RemovePinSheet: View {
    let diary: Diary
    @ObservedObject var dataManager: DataManager
    
    @Environment(\.dismiss) private var dismiss
    @State private var pin = ""
    @State private var showError = false
    @State private var errorMessage = "Incorrect PIN"
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            // Unlock icon
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "lock.open.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.orange)
            }
            
            VStack(spacing: 8) {
                Text("Remove PIN")
                    .font(.system(size: 20, weight: .semibold, design: .serif))
                
                Text("Enter current PIN to unlock \"\(diary.name)\"")
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            SecureField("Enter Current PIN", text: $pin)
                .textFieldStyle(.roundedBorder)
                .frame(width: 180)
                .multilineTextAlignment(.center)
                .focused($isFocused)
                .onSubmit {
                    verifyAndRemove()
                }
            
            if showError {
                Text(errorMessage)
                    .font(.system(size: 12))
                    .foregroundStyle(.red)
            }
            
            HStack(spacing: 16) {
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(.bordered)
                
                Button("Remove PIN") {
                    verifyAndRemove()
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .disabled(pin.isEmpty)
            }
        }
        .padding(32)
        .frame(width: 320)
        .onAppear {
            isFocused = true
        }
    }
    
    private func verifyAndRemove() {
        guard diary.verifyPin(pin) else {
            showError = true
            errorMessage = "Incorrect PIN. Please try again."
            pin = ""
            return
        }
        
        diary.removePin()
        dataManager.saveChanges()
        dismiss()
    }
}

// MARK: - Diary Book View with Lock Indicator (in DiaryHomeView)

// Note: Using DiaryBookView from HomeView.swift if available, 
// or the local definition below

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
