import SwiftUI

// Page effects for realistic diary simulation
enum PageEffectType: String, CaseIterable, Identifiable, Codable {
    case none = "None"
    case dust = "Dust"
    case aged = "Aged"
    case waterDamage = "Water Damage"
    case tearLeft = "Tear (Left)"
    case tearRight = "Tear (Right)"
    case tearCorner = "Torn Corner"
    case burned = "Burned"
    case bloodStain = "Blood Stain"
    case coffeeStain = "Coffee Stain"
    case inkSmudge = "Ink Smudge"
    case faded = "Faded"
    case crumpled = "Crumpled"
    case moldSpots = "Mold Spots"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .none: return "sparkles"
        case .dust: return "aqi.medium"
        case .aged: return "clock.fill"
        case .waterDamage: return "drop.fill"
        case .tearLeft, .tearRight: return "scissors"
        case .tearCorner: return "triangle.bottomleft.fill"
        case .burned: return "flame.fill"
        case .bloodStain: return "drop.triangle.fill"
        case .coffeeStain: return "cup.and.saucer.fill"
        case .inkSmudge: return "paintbrush.fill"
        case .faded: return "sun.max.fill"
        case .crumpled: return "rectangle.compress.vertical"
        case .moldSpots: return "leaf.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .none: return .gray
        case .dust: return .brown.opacity(0.6)
        case .aged: return .orange.opacity(0.7)
        case .waterDamage: return .blue.opacity(0.5)
        case .tearLeft, .tearRight, .tearCorner: return .gray
        case .burned: return .orange
        case .bloodStain: return .red.opacity(0.8)
        case .coffeeStain: return .brown
        case .inkSmudge: return .indigo
        case .faded: return .yellow.opacity(0.6)
        case .crumpled: return .gray.opacity(0.7)
        case .moldSpots: return .green.opacity(0.6)
        }
    }
}

struct PageEffects: Codable, Equatable {
    var effects: [PageEffectType] = []
    var intensity: Double = 0.5 // 0.0 to 1.0
    
    static let clean = PageEffects()
    
    static let vintage = PageEffects(effects: [.dust, .aged, .faded], intensity: 0.4)
    static let damaged = PageEffects(effects: [.waterDamage, .tearCorner, .moldSpots], intensity: 0.6)
    static let horror = PageEffects(effects: [.bloodStain, .burned, .crumpled], intensity: 0.7)
}

// Diary cover colors
enum DiaryColor: String, CaseIterable, Identifiable {
    case leather = "Leather Brown"
    case black = "Classic Black"
    case burgundy = "Burgundy"
    case navy = "Navy Blue"
    case forest = "Forest Green"
    case cream = "Cream"
    case maroon = "Maroon"
    case midnight = "Midnight"
    
    var id: String { rawValue }
    
    var color: Color {
        switch self {
        case .leather: return Color(red: 0.55, green: 0.35, blue: 0.2)
        case .black: return Color(red: 0.15, green: 0.15, blue: 0.15)
        case .burgundy: return Color(red: 0.5, green: 0.1, blue: 0.15)
        case .navy: return Color(red: 0.1, green: 0.15, blue: 0.35)
        case .forest: return Color(red: 0.15, green: 0.3, blue: 0.2)
        case .cream: return Color(red: 0.95, green: 0.9, blue: 0.8)
        case .maroon: return Color(red: 0.4, green: 0.1, blue: 0.1)
        case .midnight: return Color(red: 0.1, green: 0.1, blue: 0.2)
        }
    }
}

// Page count options
enum DiaryPageCount: Int, CaseIterable, Identifiable {
    case small = 50
    case medium = 100
    case large = 200
    case journal = 365
    
    var id: Int { rawValue }
    
    var name: String {
        switch self {
        case .small: return "Pocket (50 pages)"
        case .medium: return "Standard (100 pages)"
        case .large: return "Large (200 pages)"
        case .journal: return "Year Journal (365 pages)"
        }
    }
}
