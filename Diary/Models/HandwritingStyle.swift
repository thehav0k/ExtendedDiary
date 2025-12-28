import Foundation
import AppKit
import SwiftUI

struct HandwritingStyle: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var fontName: String
    var fontSize: CGFloat
    var lineSpacing: CGFloat
    var letterSpacing: CGFloat
    var slant: Double // degrees, for future use
    var inkColor: CodableColor
    var category: StyleCategory
    
    enum StyleCategory: String, Codable, CaseIterable {
        case classic = "Classic Elegance"
        case modern = "Modern Styles"
        case creative = "Creative"
        case casual = "Casual & Fun"
    }
    
    static let defaultStyles: [HandwritingStyle] = [
        // Classic Styles
        HandwritingStyle(
            id: "spencerian",
            name: "Spencerian Script",
            fontName: "SnellRoundhand",
            fontSize: 24,
            lineSpacing: 1.4,
            letterSpacing: 0.0,
            slant: 0,
            inkColor: CodableColor(nsColor: .black),
            category: .classic
        ),
        HandwritingStyle(
            id: "copperplate",
            name: "Copperplate",
            fontName: "Didot",
            fontSize: 22,
            lineSpacing: 1.5,
            letterSpacing: 0.5,
            slant: 0,
            inkColor: CodableColor(nsColor: NSColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1.0)),
            category: .classic
        ),
        HandwritingStyle(
            id: "palmer",
            name: "Palmer Method",
            fontName: "Bradley Hand",
            fontSize: 20,
            lineSpacing: 1.3,
            letterSpacing: 0.0,
            slant: 0,
            inkColor: CodableColor(nsColor: .black),
            category: .classic
        ),
        HandwritingStyle(
            id: "old-english",
            name: "Old English",
            fontName: "American Typewriter",
            fontSize: 20,
            lineSpacing: 1.5,
            letterSpacing: 0.8,
            slant: 0,
            inkColor: CodableColor(nsColor: NSColor(red: 0.15, green: 0.1, blue: 0.05, alpha: 1.0)),
            category: .classic
        ),
        
        // Modern Styles
        HandwritingStyle(
            id: "modern-cursive",
            name: "Modern Cursive",
            fontName: "Apple Chancery",
            fontSize: 22,
            lineSpacing: 1.4,
            letterSpacing: 0.2,
            slant: 0,
            inkColor: CodableColor(nsColor: NSColor(red: 0.2, green: 0.2, blue: 0.25, alpha: 1.0)),
            category: .modern
        ),
        HandwritingStyle(
            id: "architect",
            name: "Architect's Hand",
            fontName: "Avenir Next Condensed",
            fontSize: 18,
            lineSpacing: 1.6,
            letterSpacing: 1.0,
            slant: 0,
            inkColor: CodableColor(nsColor: .darkGray),
            category: .modern
        ),
        HandwritingStyle(
            id: "minimalist",
            name: "Minimalist",
            fontName: "Helvetica Neue",
            fontSize: 19,
            lineSpacing: 1.5,
            letterSpacing: 0.3,
            slant: 0,
            inkColor: CodableColor(nsColor: NSColor(red: 0.25, green: 0.25, blue: 0.25, alpha: 1.0)),
            category: .modern
        ),
        
        // Creative Styles
        HandwritingStyle(
            id: "artistic",
            name: "Artistic Script",
            fontName: "Zapfino",
            fontSize: 20,
            lineSpacing: 1.8,
            letterSpacing: 0.0,
            slant: 0,
            inkColor: CodableColor(nsColor: NSColor(red: 0.4, green: 0.2, blue: 0.3, alpha: 1.0)),
            category: .creative
        ),
        HandwritingStyle(
            id: "vintage-typewriter",
            name: "Vintage Typewriter",
            fontName: "Courier New",
            fontSize: 18,
            lineSpacing: 1.4,
            letterSpacing: 0.0,
            slant: 0,
            inkColor: CodableColor(nsColor: NSColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)),
            category: .creative
        ),
        
        // Casual & Fun
        HandwritingStyle(
            id: "friendly",
            name: "Friendly Hand",
            fontName: "Noteworthy",
            fontSize: 20,
            lineSpacing: 1.3,
            letterSpacing: 0.2,
            slant: 0,
            inkColor: CodableColor(nsColor: NSColor(red: 0.3, green: 0.3, blue: 0.4, alpha: 1.0)),
            category: .casual
        ),
        HandwritingStyle(
            id: "playful",
            name: "Playful",
            fontName: "Marker Felt",
            fontSize: 21,
            lineSpacing: 1.3,
            letterSpacing: 0.1,
            slant: 0,
            inkColor: CodableColor(nsColor: NSColor(red: 0.25, green: 0.35, blue: 0.45, alpha: 1.0)),
            category: .casual
        )
    ]
    
    // MARK: - Computed Properties
    
    var displayName: String { name }
    
    var fontDesign: Font.Design {
        switch category {
        case .classic: return .serif
        case .modern: return .default
        case .creative: return .serif
        case .casual: return .rounded
        }
    }
    
    // Default elegant style
    static let elegant: HandwritingStyle = defaultStyles.first ?? defaultStyles[0]
    
    // Grouped by category
    static var allCategories: [(String, [HandwritingStyle])] {
        StyleCategory.allCases.compactMap { category in
            let styles = defaultStyles.filter { $0.category == category }
            if styles.isEmpty { return nil }
            return (category.rawValue, styles)
        }
    }
}

// Codable wrapper for NSColor
struct CodableColor: Codable, Hashable {
    var red: CGFloat
    var green: CGFloat
    var blue: CGFloat
    var alpha: CGFloat
    
    init(nsColor: NSColor) {
        let color = nsColor.usingColorSpace(.sRGB) ?? nsColor
        self.red = color.redComponent
        self.green = color.greenComponent
        self.blue = color.blueComponent
        self.alpha = color.alphaComponent
    }
    
    var nsColor: NSColor {
        NSColor(red: red, green: green, blue: blue, alpha: alpha)
    }
    
    var color: Color {
        Color(red: red, green: green, blue: blue, opacity: alpha)
    }
}
