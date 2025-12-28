import SwiftUI

struct HomeView: View {
    @ObservedObject var dataManager: DataManager
    @State private var showNewDiarySheet = false
    @State private var selectedDiary: Diary?
    @State private var hoverDiary: Diary?
    
    let columns = [
        GridItem(.adaptive(minimum: 180, maximum: 220), spacing: 24)
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    // Header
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
                    
                    if dataManager.diaries.isEmpty {
                        // Empty state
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
                    } else {
                        // Diary grid
                        LazyVGrid(columns: columns, spacing: 24) {
                            ForEach(dataManager.diaries, id: \.id) { diary in
                                DiaryBookView(diary: diary, isHovered: hoverDiary == diary)
                                    .onTapGesture {
                                        selectedDiary = diary
                                    }
                                    .onHover { hovering in
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            hoverDiary = hovering ? diary : nil
                                        }
                                    }
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            // Clear any references before deleting
                                            if selectedDiary == diary {
                                                selectedDiary = nil
                                            }
                                            if hoverDiary == diary {
                                                hoverDiary = nil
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
                    
                    Spacer(minLength: 40)
                }
            }
            .background(Color(nsColor: .windowBackgroundColor))
            .navigationDestination(item: $selectedDiary) { diary in
                DiaryPageView(diary: diary, dataManager: dataManager)
            }
        }
        .sheet(isPresented: $showNewDiarySheet) {
            NewDiarySheet(dataManager: dataManager)
        }
    }
}

struct DiaryBookView: View {
    let diary: Diary
    let isHovered: Bool
    
    var coverColor: Color {
        DiaryColor(rawValue: diary.coverColor)?.color ?? DiaryColor.leather.color
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Book cover
            ZStack {
                // Spine shadow
                RoundedRectangle(cornerRadius: 4)
                    .fill(coverColor.opacity(0.7))
                    .offset(x: -4)
                    .frame(width: 160, height: 220)
                
                // Main cover
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [coverColor, coverColor.opacity(0.85)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 160, height: 220)
                    .overlay(
                        // Texture overlay
                        RoundedRectangle(cornerRadius: 4)
                            .fill(.white.opacity(0.03))
                    )
                    .overlay(
                        // Spine line
                        Rectangle()
                            .fill(.black.opacity(0.2))
                            .frame(width: 2)
                            .offset(x: -75),
                        alignment: .leading
                    )
                
                // Title and details
                VStack(spacing: 16) {
                    // Lock indicator
                    if diary.isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    
                    // Decorative line
                    Rectangle()
                        .fill(.white.opacity(0.3))
                        .frame(width: 80, height: 1)
                    
                    Text(diary.name)
                        .font(.system(size: 16, weight: .medium, design: .serif))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, 16)
                    
                    // Decorative line
                    Rectangle()
                        .fill(.white.opacity(0.3))
                        .frame(width: 80, height: 1)
                    
                    Spacer()
                    
                    // Page info
                    VStack(spacing: 4) {
                        Text("\(diary.usedPages) / \(diary.pageLimit)")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.7))
                        Text("pages")
                            .font(.system(size: 9, design: .serif))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    .padding(.bottom, 20)
                }
                .padding(.top, 30)
            }
            .shadow(color: .black.opacity(0.3), radius: isHovered ? 12 : 6, x: 4, y: 4)
            .scaleEffect(isHovered ? 1.02 : 1.0)
            .rotation3DEffect(.degrees(isHovered ? -3 : 0), axis: (x: 0, y: 1, z: 0))
            
            // Date with lock icon
            HStack(spacing: 4) {
                if diary.isLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                }
                Text(diary.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 11, design: .serif))
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 12)
        }
        .animation(.spring(response: 0.3), value: isHovered)
    }
}

struct NewDiarySheet: View {
    @ObservedObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var selectedColor: DiaryColor = .leather
    @State private var selectedPageCount: DiaryPageCount = .medium
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Create New Diary")
                    .font(.system(size: 20, weight: .semibold, design: .serif))
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.escape)
            }
            .padding()
            
            Divider()
            
            Form {
                Section("Diary Name") {
                    TextField("My Diary", text: $name)
                        .textFieldStyle(.roundedBorder)
                }
                
                Section("Cover Color") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 12) {
                        ForEach(DiaryColor.allCases) { color in
                            RoundedRectangle(cornerRadius: 6)
                                .fill(color.color)
                                .frame(height: 60)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6)
                                        .strokeBorder(.white.opacity(0.3), lineWidth: selectedColor == color ? 3 : 0)
                                )
                                .overlay(
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.white)
                                        .opacity(selectedColor == color ? 1 : 0)
                                )
                                .shadow(color: .black.opacity(0.2), radius: 2)
                                .onTapGesture {
                                    selectedColor = color
                                }
                        }
                    }
                }
                
                Section("Page Count") {
                    Picker("Pages", selection: $selectedPageCount) {
                        ForEach(DiaryPageCount.allCases) { count in
                            Text(count.name).tag(count)
                        }
                    }
                    .pickerStyle(.radioGroup)
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
            
            Divider()
            
            // Footer
            HStack {
                Spacer()
                Button("Create Diary") {
                    let diaryName = name.isEmpty ? "My Diary" : name
                    _ = dataManager.createDiary(name: diaryName, color: selectedColor, pageCount: selectedPageCount)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.return)
            }
            .padding()
        }
        .frame(width: 450, height: 550)
    }
}

#Preview {
    HomeView(dataManager: DataManager())
}
