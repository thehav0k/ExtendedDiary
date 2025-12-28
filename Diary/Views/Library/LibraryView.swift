import SwiftUI

struct LibraryView: View {
    @ObservedObject var dataManager: DataManager
    @Binding var selectedEntry: Entry?
    @State private var searchText = ""
    
    var filteredEntries: [Entry] {
        if searchText.isEmpty {
            return dataManager.entries
        } else {
            return dataManager.searchEntries(query: searchText)
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Inkwell")
                    .font(.system(size: 24, weight: .light, design: .serif))
                Spacer()
                Button(action: {
                    selectedEntry = dataManager.createEntry()
                }) {
                    Image(systemName: "square.and.pencil")
                }
                .buttonStyle(.borderless)
                .help("New Entry")
            }
            .padding()
            
            // Search
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search entries...", text: $searchText)
                    .textFieldStyle(.plain)
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(8)
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
            .padding(.horizontal)
            .padding(.bottom, 8)
            
            Divider()
            
            // Entries list
            if filteredEntries.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)
                    Text(searchText.isEmpty ? "No entries yet" : "No results found")
                        .font(.system(size: 14, design: .serif))
                        .foregroundStyle(.secondary)
                    
                    if searchText.isEmpty {
                        Button("Create Your First Entry") {
                            selectedEntry = dataManager.createEntry()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(filteredEntries) { entry in
                            EntryRowView(
                                entry: entry,
                                isSelected: selectedEntry?.id == entry.id
                            )
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedEntry = entry
                            }
                            .contextMenu {
                                Button(action: {
                                    dataManager.toggleFavorite(entry)
                                }) {
                                    Label(
                                        entry.isFavorite ? "Unfavorite" : "Favorite",
                                        systemImage: entry.isFavorite ? "star.fill" : "star"
                                    )
                                }
                                
                                Divider()
                                
                                Button(role: .destructive, action: {
                                    if selectedEntry?.id == entry.id {
                                        selectedEntry = nil
                                    }
                                    dataManager.deleteEntry(entry)
                                }) {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            
                            Divider()
                        }
                    }
                }
            }
        }
        .frame(minWidth: 260, idealWidth: 300)
    }
}

struct EntryRowView: View {
    let entry: Entry
    let isSelected: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    if entry.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(.yellow)
                    }
                    
                    Text(entry.title.isEmpty ? "Untitled" : entry.title)
                        .font(.system(size: 14, weight: .medium, design: .serif))
                        .lineLimit(1)
                        .foregroundStyle(entry.title.isEmpty ? .secondary : .primary)
                }
                
                if !entry.body.isEmpty {
                    Text(entry.body)
                        .font(.system(size: 12, design: .serif))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                
                HStack(spacing: 8) {
                    Text(entry.modifiedAt, style: .relative)
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                    
                    if entry.wordCount > 0 {
                        Text("•")
                            .foregroundStyle(.tertiary)
                        Text("\(entry.wordCount) words")
                            .font(.system(size: 11))
                            .foregroundStyle(.tertiary)
                    }
                }
            }
            
            Spacer()
        }
        .padding(12)
        .background(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
    }
}
