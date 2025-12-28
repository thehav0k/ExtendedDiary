import AppKit
import Foundation

class HandwritingRenderer {
    
    // Line spacing constants - shared between paper lines and text
    private let ruledLineSpacing: CGFloat = 32.0
    private let gridSpacing: CGFloat = 24.0
    private let dotSpacing: CGFloat = 20.0
    
    // Render text with handwriting style to an NSImage
    func render(text: String, style: HandwritingStyle, paperStyle: PaperStyle, size: CGSize, date: Date? = nil, effects: PageEffects = .clean) -> NSImage {
        let image = NSImage(size: size)
        
        image.lockFocus()
        
        // Draw paper background
        drawPaperBackground(paperStyle: paperStyle, size: size)
        
        // Add diary-like effects (basic)
        drawPageEffects(paperStyle: paperStyle, size: size)
        
        // Draw date stamp if provided
        if let date = date {
            drawDateStamp(date: date, paperStyle: paperStyle, size: size)
        }
        
        // Draw decorative elements
        drawPageDecorations(paperStyle: paperStyle, size: size)
        
        // Draw text with handwriting style - ALIGNED to paper lines
        drawText(text: text, style: style, paperStyle: paperStyle, size: size)
        
        // Apply custom page effects (damage, stains, etc.)
        if !effects.effects.isEmpty {
            drawCustomEffects(effects: effects, size: size)
        }
        
        image.unlockFocus()
        
        return image
    }
    
    // MARK: - Custom Page Effects
    
    private func drawCustomEffects(effects: PageEffects, size: CGSize) {
        for effect in effects.effects {
            switch effect {
            case .none:
                break
            case .dust:
                drawDustEffect(size: size, intensity: effects.intensity)
            case .aged:
                drawAgedEffect(size: size, intensity: effects.intensity)
            case .waterDamage:
                drawWaterDamage(size: size, intensity: effects.intensity)
            case .tearLeft:
                drawTear(size: size, side: .left, intensity: effects.intensity)
            case .tearRight:
                drawTear(size: size, side: .right, intensity: effects.intensity)
            case .tearCorner:
                drawTornCorner(size: size, intensity: effects.intensity)
            case .burned:
                drawBurnEffect(size: size, intensity: effects.intensity)
            case .bloodStain:
                drawBloodStain(size: size, intensity: effects.intensity)
            case .coffeeStain:
                drawCoffeeStain(size: size, intensity: effects.intensity)
            case .inkSmudge:
                drawInkSmudge(size: size, intensity: effects.intensity)
            case .faded:
                drawFadedEffect(size: size, intensity: effects.intensity)
            case .crumpled:
                drawCrumpledEffect(size: size, intensity: effects.intensity)
            case .moldSpots:
                drawMoldSpots(size: size, intensity: effects.intensity)
            }
        }
    }
    
    private func drawDustEffect(size: CGSize, intensity: CGFloat) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        let particleCount = Int(intensity * 200)
        for _ in 0..<particleCount {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: 0...size.height)
            let radius = CGFloat.random(in: 0.5...3.0)
            let alpha = CGFloat.random(in: 0.1...0.3) * intensity
            
            NSColor(white: CGFloat.random(in: 0.3...0.6), alpha: alpha).setFill()
            context.fillEllipse(in: CGRect(x: x, y: y, width: radius, height: radius))
        }
    }
    
    private func drawAgedEffect(size: CGSize, intensity: CGFloat) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // Sepia/yellowing overlay
        let agingColor = NSColor(red: 0.7, green: 0.5, blue: 0.2, alpha: intensity * 0.15)
        agingColor.setFill()
        context.fill(CGRect(origin: .zero, size: size))
        
        // Dark edges (vignette)
        let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: [
                NSColor.clear.cgColor,
                NSColor(white: 0.3, alpha: intensity * 0.3).cgColor
            ] as CFArray,
            locations: [0.5, 1.0]
        )
        
        if let gradient = gradient {
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = max(size.width, size.height) * 0.7
            context.drawRadialGradient(gradient, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
        }
        
        // Age spots
        for _ in 0..<Int(intensity * 30) {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: 0...size.height)
            let radius = CGFloat.random(in: 2...8)
            let alpha = CGFloat.random(in: 0.05...0.15) * intensity
            
            NSColor(red: 0.5, green: 0.35, blue: 0.2, alpha: alpha).setFill()
            context.fillEllipse(in: CGRect(x: x, y: y, width: radius, height: radius * 0.8))
        }
    }
    
    private func drawWaterDamage(size: CGSize, intensity: CGFloat) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // Water stain rings
        let stainCount = Int(intensity * 3) + 1
        for _ in 0..<stainCount {
            let centerX = CGFloat.random(in: size.width * 0.1...size.width * 0.9)
            let centerY = CGFloat.random(in: size.height * 0.1...size.height * 0.9)
            let radius = CGFloat.random(in: 40...120) * intensity
            
            // Outer ring
            let ringColor = NSColor(red: 0.6, green: 0.5, blue: 0.4, alpha: 0.2 * intensity)
            ringColor.setStroke()
            
            let path = NSBezierPath(ovalIn: CGRect(
                x: centerX - radius,
                y: centerY - radius,
                width: radius * 2,
                height: radius * 2
            ))
            path.lineWidth = CGFloat.random(in: 2...6)
            path.stroke()
            
            // Inner stain
            let innerColor = NSColor(red: 0.7, green: 0.6, blue: 0.5, alpha: 0.08 * intensity)
            innerColor.setFill()
            context.fillEllipse(in: CGRect(
                x: centerX - radius * 0.8,
                y: centerY - radius * 0.8,
                width: radius * 1.6,
                height: radius * 1.6
            ))
        }
        
        // Warped paper effect (wavy lines)
        NSColor(white: 0.5, alpha: 0.1 * intensity).setStroke()
        for i in 0..<Int(intensity * 5) {
            let path = NSBezierPath()
            let y = CGFloat(i) * 80 + CGFloat.random(in: 50...150)
            path.move(to: NSPoint(x: 0, y: y))
            for x in stride(from: 0, to: size.width, by: 30) {
                let waveY = y + sin(x * 0.02) * 5 * intensity
                path.line(to: NSPoint(x: x, y: waveY))
            }
            path.lineWidth = 0.5
            path.stroke()
        }
    }
    
    private enum TearSide {
        case left, right
    }
    
    private func drawTear(size: CGSize, side: TearSide, intensity: CGFloat) {
        guard NSGraphicsContext.current?.cgContext != nil else { return }
        
        let tearWidth = 30 * intensity
        let path = NSBezierPath()
        
        let startX: CGFloat = side == .left ? 0 : size.width
        let direction: CGFloat = side == .left ? 1 : -1
        
        // Create jagged tear edge
        path.move(to: NSPoint(x: startX, y: 0))
        
        var y: CGFloat = 0
        while y < size.height {
            let x = startX + direction * CGFloat.random(in: 5...tearWidth)
            y += CGFloat.random(in: 10...30)
            path.line(to: NSPoint(x: x, y: min(y, size.height)))
        }
        
        path.line(to: NSPoint(x: startX, y: size.height))
        path.close()
        
        // Fill with paper edge color
        NSColor(white: 0.85, alpha: 0.9).setFill()
        path.fill()
        
        // Draw shadow on tear edge
        let shadowColor = NSColor(white: 0.3, alpha: 0.3 * intensity)
        shadowColor.setStroke()
        path.lineWidth = 2
        path.stroke()
    }
    
    private func drawTornCorner(size: CGSize, intensity: CGFloat) {
        guard NSGraphicsContext.current?.cgContext != nil else { return }
        
        let cornerSize = 60 * intensity
        
        // Draw torn corner (top-right)
        let path = NSBezierPath()
        path.move(to: NSPoint(x: size.width, y: size.height))
        path.line(to: NSPoint(x: size.width - cornerSize, y: size.height))
        
        // Jagged tear line
        var x = size.width - cornerSize
        var y = size.height
        while y > size.height - cornerSize {
            x += CGFloat.random(in: 5...15)
            y -= CGFloat.random(in: 8...20)
            path.line(to: NSPoint(x: min(x, size.width), y: max(y, size.height - cornerSize)))
        }
        
        path.line(to: NSPoint(x: size.width, y: size.height - cornerSize))
        path.close()
        
        // Show torn paper edge
        NSColor(white: 0.9, alpha: 0.95).setFill()
        path.fill()
        
        // Dark edge
        NSColor(white: 0.4, alpha: 0.5 * intensity).setStroke()
        path.lineWidth = 1.5
        path.stroke()
    }
    
    private func drawBurnEffect(size: CGSize, intensity: CGFloat) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // Burned edges
        let burnWidth = 40 * intensity
        
        // Bottom edge burn
        for i in 0..<Int(size.width / 5) {
            let x = CGFloat(i) * 5
            let burnHeight = CGFloat.random(in: 10...burnWidth)
            
            // Black charred part
            let charColor = NSColor(red: 0.1, green: 0.08, blue: 0.05, alpha: 0.8 * intensity)
            charColor.setFill()
            context.fill(CGRect(x: x, y: 0, width: 6, height: burnHeight * 0.4))
            
            // Brown burned part
            let brownColor = NSColor(red: 0.3, green: 0.15, blue: 0.05, alpha: 0.6 * intensity)
            brownColor.setFill()
            context.fill(CGRect(x: x, y: burnHeight * 0.4, width: 6, height: burnHeight * 0.6))
        }
        
        // Burn holes
        for _ in 0..<Int(intensity * 3) {
            let x = CGFloat.random(in: size.width * 0.2...size.width * 0.8)
            let y = CGFloat.random(in: size.height * 0.1...size.height * 0.3)
            let radius = CGFloat.random(in: 10...30) * intensity
            
            // Black hole
            NSColor(red: 0.1, green: 0.08, blue: 0.05, alpha: 0.9).setFill()
            context.fillEllipse(in: CGRect(x: x, y: y, width: radius, height: radius * 0.8))
            
            // Brown edge
            let edgeColor = NSColor(red: 0.35, green: 0.2, blue: 0.1, alpha: 0.7)
            edgeColor.setStroke()
            let edgePath = NSBezierPath(ovalIn: CGRect(x: x - 2, y: y - 2, width: radius + 4, height: radius * 0.8 + 4))
            edgePath.lineWidth = 3
            edgePath.stroke()
        }
    }
    
    private func drawBloodStain(size: CGSize, intensity: CGFloat) {
        guard NSGraphicsContext.current?.cgContext != nil else { return }
        
        // Main blood stains
        for _ in 0..<Int(intensity * 2) + 1 {
            let centerX = CGFloat.random(in: size.width * 0.2...size.width * 0.8)
            let centerY = CGFloat.random(in: size.height * 0.2...size.height * 0.8)
            let radius = CGFloat.random(in: 30...80) * intensity
            
            // Dark blood color
            let bloodColor = NSColor(red: 0.4, green: 0.05, blue: 0.05, alpha: 0.7 * intensity)
            bloodColor.setFill()
            
            // Irregular shape
            let path = NSBezierPath()
            path.move(to: NSPoint(x: centerX + radius, y: centerY))
            
            for angle in stride(from: 0.0, to: CGFloat.pi * 2, by: 0.3) {
                let r = radius * CGFloat.random(in: 0.6...1.2)
                let x = centerX + cos(angle) * r
                let y = centerY + sin(angle) * r
                path.line(to: NSPoint(x: x, y: y))
            }
            path.close()
            path.fill()
            
            // Drip trails
            for _ in 0..<Int(intensity * 3) {
                let dripX = centerX + CGFloat.random(in: -radius...radius)
                let dripY = centerY - radius
                let dripLength = CGFloat.random(in: 20...60) * intensity
                
                let dripPath = NSBezierPath()
                dripPath.move(to: NSPoint(x: dripX, y: dripY))
                dripPath.line(to: NSPoint(x: dripX + CGFloat.random(in: -5...5), y: dripY - dripLength))
                dripPath.lineWidth = CGFloat.random(in: 2...5)
                
                NSColor(red: 0.35, green: 0.02, blue: 0.02, alpha: 0.6 * intensity).setStroke()
                dripPath.stroke()
            }
        }
    }
    
    private func drawCoffeeStain(size: CGSize, intensity: CGFloat) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // Coffee ring stain
        let centerX = CGFloat.random(in: size.width * 0.3...size.width * 0.7)
        let centerY = CGFloat.random(in: size.height * 0.3...size.height * 0.7)
        let radius = CGFloat.random(in: 40...80) * intensity
        
        // Outer ring
        let ringColor = NSColor(red: 0.4, green: 0.25, blue: 0.15, alpha: 0.5 * intensity)
        ringColor.setStroke()
        
        let ringPath = NSBezierPath(ovalIn: CGRect(
            x: centerX - radius,
            y: centerY - radius,
            width: radius * 2,
            height: radius * 2
        ))
        ringPath.lineWidth = CGFloat.random(in: 4...10)
        ringPath.stroke()
        
        // Inner stain
        let innerColor = NSColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 0.15 * intensity)
        innerColor.setFill()
        context.fillEllipse(in: CGRect(
            x: centerX - radius * 0.9,
            y: centerY - radius * 0.9,
            width: radius * 1.8,
            height: radius * 1.8
        ))
        
        // Small splatter
        for _ in 0..<Int(intensity * 5) {
            let spotX = centerX + CGFloat.random(in: -radius * 1.5...radius * 1.5)
            let spotY = centerY + CGFloat.random(in: -radius * 1.5...radius * 1.5)
            let spotSize = CGFloat.random(in: 3...10)
            
            NSColor(red: 0.45, green: 0.3, blue: 0.18, alpha: 0.4 * intensity).setFill()
            context.fillEllipse(in: CGRect(x: spotX, y: spotY, width: spotSize, height: spotSize * 0.9))
        }
    }
    
    private func drawInkSmudge(size: CGSize, intensity: CGFloat) {
        guard NSGraphicsContext.current?.cgContext != nil else { return }
        
        for _ in 0..<Int(intensity * 4) + 1 {
            let x = CGFloat.random(in: size.width * 0.1...size.width * 0.9)
            let y = CGFloat.random(in: size.height * 0.2...size.height * 0.8)
            let width = CGFloat.random(in: 20...60) * intensity
            let height = CGFloat.random(in: 5...15) * intensity
            
            // Smudge
            let smudgeColor = NSColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 0.3 * intensity)
            smudgeColor.setFill()
            
            let rect = CGRect(x: x, y: y, width: width, height: height)
            let path = NSBezierPath(roundedRect: rect, xRadius: height / 2, yRadius: height / 2)
            path.fill()
        }
    }
    
    private func drawFadedEffect(size: CGSize, intensity: CGFloat) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // White/faded overlay
        let fadeColor = NSColor(white: 1.0, alpha: 0.3 * intensity)
        fadeColor.setFill()
        context.fill(CGRect(origin: .zero, size: size))
        
        // Sun bleach spots
        for _ in 0..<Int(intensity * 3) {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: size.height * 0.5...size.height)
            let radius = CGFloat.random(in: 50...150) * intensity
            
            let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [
                    NSColor(white: 1.0, alpha: 0.4 * intensity).cgColor,
                    NSColor.clear.cgColor
                ] as CFArray,
                locations: [0.0, 1.0]
            )
            
            if let gradient = gradient {
                context.drawRadialGradient(gradient, startCenter: CGPoint(x: x, y: y), startRadius: 0, endCenter: CGPoint(x: x, y: y), endRadius: radius, options: [])
            }
        }
    }
    
    private func drawCrumpledEffect(size: CGSize, intensity: CGFloat) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // Crease lines
        let creaseCount = Int(intensity * 8) + 2
        for _ in 0..<creaseCount {
            let path = NSBezierPath()
            
            // Random crease
            let startX = CGFloat.random(in: 0...size.width)
            let startY = CGFloat.random(in: 0...size.height)
            let endX = startX + CGFloat.random(in: -200...200)
            let endY = startY + CGFloat.random(in: -200...200)
            
            path.move(to: NSPoint(x: startX, y: startY))
            path.line(to: NSPoint(x: endX, y: endY))
            
            // Light side
            NSColor(white: 0.95, alpha: 0.3 * intensity).setStroke()
            path.lineWidth = 1
            path.stroke()
            
            // Shadow side
            let shadowPath = NSBezierPath()
            shadowPath.move(to: NSPoint(x: startX + 1, y: startY - 1))
            shadowPath.line(to: NSPoint(x: endX + 1, y: endY - 1))
            NSColor(white: 0.5, alpha: 0.2 * intensity).setStroke()
            shadowPath.lineWidth = 0.5
            shadowPath.stroke()
        }
        
        // Overall texture
        for _ in 0..<Int(intensity * 100) {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: 0...size.height)
            let shade = CGFloat.random(in: 0.4...0.8)
            let alpha = CGFloat.random(in: 0.02...0.08) * intensity
            
            NSColor(white: shade, alpha: alpha).setFill()
            context.fill(CGRect(x: x, y: y, width: 2, height: 2))
        }
    }
    
    private func drawMoldSpots(size: CGSize, intensity: CGFloat) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // Clusters of mold spots
        let clusterCount = Int(intensity * 3) + 1
        for _ in 0..<clusterCount {
            let clusterX = CGFloat.random(in: size.width * 0.1...size.width * 0.9)
            let clusterY = CGFloat.random(in: size.height * 0.1...size.height * 0.9)
            
            // Multiple spots per cluster
            for _ in 0..<Int(intensity * 15) + 5 {
                let x = clusterX + CGFloat.random(in: -40...40)
                let y = clusterY + CGFloat.random(in: -40...40)
                let radius = CGFloat.random(in: 2...8)
                
                // Green/black mold colors
                let green = CGFloat.random(in: 0.2...0.4)
                let moldColor = NSColor(red: 0.1, green: green, blue: 0.1, alpha: 0.5 * intensity)
                moldColor.setFill()
                context.fillEllipse(in: CGRect(x: x, y: y, width: radius, height: radius))
            }
        }
    }
    
    private func getLineSpacing(for paperStyle: PaperStyle) -> CGFloat {
        switch paperStyle.lineStyle {
        case .none:
            return ruledLineSpacing // Default spacing for blank paper
        case .ruled:
            return ruledLineSpacing
        case .grid:
            return gridSpacing
        case .dotGrid:
            return dotSpacing
        }
    }
    
    private func drawPaperBackground(paperStyle: PaperStyle, size: CGSize) {
        // Fill background color
        paperStyle.backgroundColor.nsColor.setFill()
        NSRect(origin: .zero, size: size).fill()
        
        // Add subtle paper texture
        if paperStyle.textureIntensity > 0 {
            drawPaperTexture(intensity: paperStyle.textureIntensity, size: size)
        }
        
        // Draw lines based on style
        switch paperStyle.lineStyle {
        case .none:
            break
        case .ruled:
            drawRuledLines(paperStyle: paperStyle, size: size)
        case .grid:
            drawGrid(paperStyle: paperStyle, size: size)
        case .dotGrid:
            drawDotGrid(paperStyle: paperStyle, size: size)
        }
    }
    
    private func drawPaperTexture(intensity: CGFloat, size: CGSize) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // Create a subtle noise texture
        for _ in 0..<Int(size.width * size.height * intensity * 0.001) {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: 0...size.height)
            let alpha = CGFloat.random(in: 0.01...0.05) * intensity
            
            NSColor(white: CGFloat.random(in: 0.3...0.7), alpha: alpha).setFill()
            context.fill(CGRect(x: x, y: y, width: 1, height: 1))
        }
    }
    
    private func drawRuledLines(paperStyle: PaperStyle, size: CGSize) {
        paperStyle.lineColor.nsColor.setStroke()
        
        let path = NSBezierPath()
        path.lineWidth = 0.5
        
        // Draw lines from top to bottom (macOS coordinates: Y increases upward)
        var y = size.height - paperStyle.marginTop - ruledLineSpacing
        while y > 40 {
            path.move(to: NSPoint(x: paperStyle.marginLeft * 0.7, y: y))
            path.line(to: NSPoint(x: size.width - 60, y: y))
            y -= ruledLineSpacing
        }
        
        path.stroke()
    }
    
    private func drawGrid(paperStyle: PaperStyle, size: CGSize) {
        paperStyle.lineColor.nsColor.setStroke()
        
        let path = NSBezierPath()
        path.lineWidth = 0.3
        
        // Vertical lines
        var x = paperStyle.marginLeft
        while x < size.width - 60 {
            path.move(to: NSPoint(x: x, y: 40))
            path.line(to: NSPoint(x: x, y: size.height - paperStyle.marginTop))
            x += gridSpacing
        }
        
        // Horizontal lines - from top to bottom
        var y = size.height - paperStyle.marginTop - gridSpacing
        while y > 40 {
            path.move(to: NSPoint(x: paperStyle.marginLeft, y: y))
            path.line(to: NSPoint(x: size.width - 60, y: y))
            y -= gridSpacing
        }
        
        path.stroke()
    }
    
    private func drawDotGrid(paperStyle: PaperStyle, size: CGSize) {
        paperStyle.lineColor.nsColor.setFill()
        
        // Draw dots from top to bottom
        var y = size.height - paperStyle.marginTop - dotSpacing
        while y > 40 {
            var x = paperStyle.marginLeft
            while x < size.width - 60 {
                let rect = CGRect(x: x - 1, y: y - 1, width: 2, height: 2)
                NSBezierPath(ovalIn: rect).fill()
                x += dotSpacing
            }
            y -= dotSpacing
        }
    }
    
    private func drawText(text: String, style: HandwritingStyle, paperStyle: PaperStyle, size: CGSize) {
        guard !text.isEmpty else { return }
        
        // Get line spacing that matches the paper
        let lineSpacing = getLineSpacing(for: paperStyle)
        
        // Get font
        let font = NSFont(name: style.fontName, size: style.fontSize) ?? NSFont.systemFont(ofSize: style.fontSize)
        
        // Calculate text area
        let textAreaWidth = size.width - paperStyle.marginLeft - 60
        
        // Split text into lines that fit the width
        let lines = wrapText(text, font: font, style: style, maxWidth: textAreaWidth)
        
        // Calculate starting Y position (from top, accounting for macOS coordinate system)
        // In macOS, Y increases upward, so we start from the top
        var currentY = size.height - paperStyle.marginTop - lineSpacing
        
        // Adjust for font metrics to sit on the line properly
        let fontDescender = font.descender
        let baselineOffset = fontDescender * 0.3 // Fine-tune to sit nicely on line
        
        for line in lines {
            if currentY < 40 { break } // Stop if we've run out of space
            
            // Create attributed string for this line
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .left
            
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: style.inkColor.nsColor,
                .kern: style.letterSpacing
            ]
            
            let attributedLine = NSAttributedString(string: line, attributes: attributes)
            
            // Draw at position aligned to grid line
            // The baseline should sit ON the line
            let drawPoint = NSPoint(
                x: paperStyle.marginLeft,
                y: currentY + baselineOffset
            )
            
            attributedLine.draw(at: drawPoint)
            
            // Move to next line
            currentY -= lineSpacing
        }
    }
    
    // Wrap text to fit within maxWidth
    private func wrapText(_ text: String, font: NSFont, style: HandwritingStyle, maxWidth: CGFloat) -> [String] {
        var lines: [String] = []
        let paragraphs = text.components(separatedBy: "\n")
        
        for paragraph in paragraphs {
            if paragraph.isEmpty {
                lines.append("")
                continue
            }
            
            let words = paragraph.components(separatedBy: " ")
            var currentLine = ""
            
            for word in words {
                let testLine = currentLine.isEmpty ? word : currentLine + " " + word
                let testSize = (testLine as NSString).size(withAttributes: [
                    .font: font,
                    .kern: style.letterSpacing
                ])
                
                if testSize.width <= maxWidth {
                    currentLine = testLine
                } else {
                    if !currentLine.isEmpty {
                        lines.append(currentLine)
                    }
                    currentLine = word
                }
            }
            
            if !currentLine.isEmpty {
                lines.append(currentLine)
            }
        }
        
        return lines
    }
    
    func createAttributedString(text: String, style: HandwritingStyle) -> NSAttributedString {
        guard let font = NSFont(name: style.fontName, size: style.fontSize) else {
            // Fallback to system font if custom font not found
            let fallbackFont = NSFont.systemFont(ofSize: style.fontSize)
            return NSAttributedString(string: text, attributes: [
                .font: fallbackFont,
                .foregroundColor: style.inkColor.nsColor
            ])
        }
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = style.lineSpacing * style.fontSize * 0.3
        paragraphStyle.alignment = .left
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: style.inkColor.nsColor,
            .paragraphStyle: paragraphStyle,
            .kern: style.letterSpacing
        ]
        
        return NSAttributedString(string: text, attributes: attributes)
    }
    
    // Add subtle randomization to simulate handwriting variation
    func addHandwritingVariation(to text: String, style: HandwritingStyle) -> NSAttributedString {
        let attributedString = NSMutableAttributedString(string: text)
        let baseFont = NSFont(name: style.fontName, size: style.fontSize) ?? NSFont.systemFont(ofSize: style.fontSize)
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = style.lineSpacing * style.fontSize * 0.3
        
        // Apply base attributes
        attributedString.addAttributes([
            .font: baseFont,
            .foregroundColor: style.inkColor.nsColor,
            .paragraphStyle: paragraphStyle
        ], range: NSRange(location: 0, length: attributedString.length))
        
        // Add subtle variations to individual characters
        let words = text.components(separatedBy: " ")
        var currentIndex = 0
        
        for word in words {
            let wordLength = word.count
            let wordRange = NSRange(location: currentIndex, length: wordLength)
            
            // Random kerning variation per word (-0.3 to +0.3)
            let kernVariation = CGFloat.random(in: -0.3...0.3)
            attributedString.addAttribute(.kern, value: style.letterSpacing + kernVariation, range: wordRange)
            
            // Random baseline offset per word (-0.2 to +0.2)
            let baselineVariation = CGFloat.random(in: -0.2...0.2)
            attributedString.addAttribute(.baselineOffset, value: baselineVariation, range: wordRange)
            
            currentIndex += wordLength + 1 // +1 for space
        }
        
        return attributedString
    }
    
    // MARK: - Diary-Like Effects
    
    private func drawPageEffects(paperStyle: PaperStyle, size: CGSize) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // Add dust spots and aging marks
        let dustCount = Int(paperStyle.textureIntensity * 50)
        for _ in 0..<dustCount {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: 0...size.height)
            let radius = CGFloat.random(in: 0.5...2.0)
            let alpha = CGFloat.random(in: 0.05...0.15) * paperStyle.textureIntensity
            
            NSColor(white: 0.4, alpha: alpha).setFill()
            context.fillEllipse(in: CGRect(x: x, y: y, width: radius, height: radius))
        }
        
        // Add subtle edge wear/distortion
        if paperStyle.textureIntensity > 0.2 {
            drawEdgeWear(size: size, intensity: paperStyle.textureIntensity)
        }
        
        // Add occasional ink smudges
        if paperStyle.textureIntensity > 0.15 {
            drawInkSmudges(size: size, intensity: paperStyle.textureIntensity)
        }
    }
    
    private func drawEdgeWear(size: CGSize, intensity: CGFloat) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // Darken edges slightly
        let edgeColor = NSColor(white: 0.8, alpha: intensity * 0.1)
        edgeColor.setFill()
        
        // Top edge
        context.fill(CGRect(x: 0, y: size.height - 20, width: size.width, height: 20))
        // Bottom edge
        context.fill(CGRect(x: 0, y: 0, width: size.width, height: 20))
        // Left edge
        context.fill(CGRect(x: 0, y: 0, width: 20, height: size.height))
        // Right edge
        context.fill(CGRect(x: size.width - 20, y: 0, width: 20, height: size.height))
    }
    
    private func drawInkSmudges(size: CGSize, intensity: CGFloat) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        let smudgeCount = Int(intensity * 3)
        for _ in 0..<smudgeCount {
            let x = CGFloat.random(in: size.width * 0.1...size.width * 0.9)
            let y = CGFloat.random(in: size.height * 0.2...size.height * 0.8)
            let width = CGFloat.random(in: 3...8)
            let height = CGFloat.random(in: 2...5)
            let alpha = CGFloat.random(in: 0.02...0.06)
            
            NSColor(red: 0.2, green: 0.2, blue: 0.3, alpha: alpha).setFill()
            context.fillEllipse(in: CGRect(x: x, y: y, width: width, height: height))
        }
    }
    
    private func drawDateStamp(date: Date, paperStyle: PaperStyle, size: CGSize) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long
        dateFormatter.timeStyle = .none
        
        let dateString = dateFormatter.string(from: date)
        
        // Create elegant date stamp
        let font = NSFont(name: "Didot", size: 14) ?? NSFont.systemFont(ofSize: 14, weight: .light)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor(white: 0.3, alpha: 0.6)
        ]
        
        let attributedDate = NSAttributedString(string: dateString, attributes: attributes)
        let dateSize = attributedDate.size()
        
        // Position at top right
        let dateRect = CGRect(
            x: size.width - dateSize.width - 60,
            y: size.height - paperStyle.marginTop + 10,
            width: dateSize.width,
            height: dateSize.height
        )
        
        attributedDate.draw(in: dateRect)
    }
    
    private func drawPageDecorations(paperStyle: PaperStyle, size: CGSize) {
        guard paperStyle.textureIntensity > 0.2 else { return }
        
        // Draw elegant corner flourishes
        drawCornerFlourish(at: .topLeft, size: size, margin: paperStyle.marginLeft)
        drawCornerFlourish(at: .topRight, size: size, margin: paperStyle.marginLeft)
    }
    
    private enum Corner {
        case topLeft, topRight
    }
    
    private func drawCornerFlourish(at corner: Corner, size: CGSize, margin: CGFloat) {
        let path = NSBezierPath()
        path.lineWidth = 0.5
        
        NSColor(white: 0.5, alpha: 0.3).setStroke()
        
        let offset: CGFloat = 30
        
        switch corner {
        case .topLeft:
            let startX = margin - 10
            let startY = size.height - offset
            
            path.move(to: NSPoint(x: startX, y: startY))
            path.curve(
                to: NSPoint(x: startX + 15, y: startY + 15),
                controlPoint1: NSPoint(x: startX + 5, y: startY),
                controlPoint2: NSPoint(x: startX + 10, y: startY + 10)
            )
            
        case .topRight:
            let startX = size.width - margin + 10
            let startY = size.height - offset
            
            path.move(to: NSPoint(x: startX, y: startY))
            path.curve(
                to: NSPoint(x: startX - 15, y: startY + 15),
                controlPoint1: NSPoint(x: startX - 5, y: startY),
                controlPoint2: NSPoint(x: startX - 10, y: startY + 10)
            )
        }
        
        path.stroke()
    }
}

