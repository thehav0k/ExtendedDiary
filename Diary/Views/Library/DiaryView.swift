import SwiftUI

struct DiaryView: View {
    @ObservedObject var dataManager: DataManager
    @Binding var selectedEntry: Entry?
    @State private var selectedDate = Date()
    @State private var showingDatePicker = false
    
    private var entriesByDate: [Date: [Entry]] {
        Dictionary(grouping: dataManager.entries) { entry in
            Calendar.current.startOfDay(for: entry.createdAt)
        }
    }
    
    private var sortedDates: [Date] {
        entriesByDate.keys.sorted(by: >)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "book.closed")
                            .font(.system(size: 32))
                            .foregroundStyle(.secondary)
                        Text("My Diary")
                            .font(.system(size: 32, weight: .light, design: .serif))
                    }
                    .padding(.top, 24)
                    
                    Text("\(dataManager.entries.count) entries • \(totalWords) words written")
                        .font(.system(size: 13, design: .serif))
                        .foregroundStyle(.secondary)
                }
                
                Divider()
                    .padding(.horizontal)
                
                // Timeline view
                LazyVStack(spacing: 32) {
                    ForEach(sortedDates, id: \.self) { date in
                        DiarySectionView(
                            date: date,
                            entries: entriesByDate[date] ?? [],
                            selectedEntry: $selectedEntry
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .frame(minWidth: 300, idealWidth: 350)
    }
    
    private var totalWords: Int {
        dataManager.entries.reduce(0) { $0 + Int($1.wordCount) }
    }
}

struct DiarySectionView: View {
    let date: Date
    let entries: [Entry]
    @Binding var selectedEntry: Entry?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Date header
            HStack(spacing: 12) {
                VStack(alignment: .center, spacing: 2) {
                    Text(date, format: .dateTime.day())
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                    Text(date, format: .dateTime.month(.abbreviated))
                        .font(.system(size: 11, weight: .medium, design: .serif))
                        .textCase(.uppercase)
                }
                .frame(width: 50)
                .padding(8)
                .background(Color.accentColor.opacity(0.1))
                .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(date, format: .dateTime.weekday(.wide))
                        .font(.system(size: 15, weight: .medium, design: .serif))
                    Text(date, format: .dateTime.year())
                        .font(.system(size: 12, design: .serif))
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Text("\(entries.count) \(entries.count == 1 ? "entry" : "entries")")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }
            
            // Entries for this date
            VStack(spacing: 8) {
                ForEach(entries) { entry in
                    DiaryEntryCardView(entry: entry, isSelected: selectedEntry?.id == entry.id)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedEntry = entry
                        }
                }
            }
        }
    }
}

struct DiaryEntryCardView: View {
    let entry: Entry
    let isSelected: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Time indicator
            VStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.system(size: 10))
                Text(entry.createdAt, style: .time)
                    .font(.system(size: 10, design: .monospaced))
            }
            .foregroundStyle(.tertiary)
            .frame(width: 50)
            
            // Content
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
                }
                
                if !entry.body.isEmpty {
                    Text(entry.body)
                        .font(.system(size: 12, design: .serif))
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }
                
                HStack(spacing: 8) {
                    if entry.wordCount > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "text.alignleft")
                                .font(.system(size: 9))
                            Text("\(entry.wordCount) words")
                                .font(.system(size: 10))
                        }
                        .foregroundStyle(.tertiary)
                    }
                }
            }
            
            Spacer()
        }
        .padding(12)
        .background(isSelected ? Color.accentColor.opacity(0.15) : Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isSelected ? Color.accentColor.opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }
}
