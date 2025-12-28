import Foundation
import AppKit

struct PaperStyle: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var backgroundColor: CodableColor
    var lineStyle: LineStyle
    var lineColor: CodableColor
    var marginLeft: CGFloat
    var marginTop: CGFloat
    var textureIntensity: CGFloat // 0.0 to 1.0
    
    enum LineStyle: String, Codable, CaseIterable {
        case none = "None"
        case ruled = "Ruled Lines"
        case grid = "Grid"
        case dotGrid = "Dot Grid"
    }
    
    static let defaultPapers: [PaperStyle] = [
        PaperStyle(
            id: "cotton-white",
            name: "Cotton White",
            backgroundColor: CodableColor(nsColor: NSColor(red: 1.0, green: 1.0, blue: 0.98, alpha: 1.0)),
            lineStyle: .none,
            lineColor: CodableColor(nsColor: .clear),
            marginLeft: 80,
            marginTop: 60,
            textureIntensity: 0.1
        ),
        PaperStyle(
            id: "ruled-paper",
            name: "Ruled Paper",
            backgroundColor: CodableColor(nsColor: NSColor(red: 0.98, green: 0.98, blue: 0.96, alpha: 1.0)),
            lineStyle: .ruled,
            lineColor: CodableColor(nsColor: NSColor(red: 0.7, green: 0.8, blue: 0.9, alpha: 0.4)),
            marginLeft: 80,
            marginTop: 60,
            textureIntensity: 0.15
        ),
        PaperStyle(
            id: "grid-paper",
            name: "Grid Paper",
            backgroundColor: CodableColor(nsColor: NSColor(red: 0.99, green: 0.99, blue: 0.97, alpha: 1.0)),
            lineStyle: .grid,
            lineColor: CodableColor(nsColor: NSColor(red: 0.8, green: 0.85, blue: 0.9, alpha: 0.3)),
            marginLeft: 60,
            marginTop: 60,
            textureIntensity: 0.08
        ),
        PaperStyle(
            id: "parchment",
            name: "Vintage Parchment",
            backgroundColor: CodableColor(nsColor: NSColor(red: 0.96, green: 0.93, blue: 0.85, alpha: 1.0)),
            lineStyle: .none,
            lineColor: CodableColor(nsColor: .clear),
            marginLeft: 100,
            marginTop: 80,
            textureIntensity: 0.3
        ),
        PaperStyle(
            id: "dot-grid",
            name: "Dot Grid",
            backgroundColor: CodableColor(nsColor: NSColor(red: 0.99, green: 0.99, blue: 0.98, alpha: 1.0)),
            lineStyle: .dotGrid,
            lineColor: CodableColor(nsColor: NSColor(red: 0.75, green: 0.75, blue: 0.75, alpha: 0.5)),
            marginLeft: 60,
            marginTop: 60,
            textureIntensity: 0.05
        )
    ]
    
    // Default classic style (first paper)
    static let classic: PaperStyle = defaultPapers[0]
}
