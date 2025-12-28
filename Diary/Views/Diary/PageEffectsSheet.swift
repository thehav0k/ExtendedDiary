import SwiftUI

struct PageEffectsSheet: View {
    let entry: Entry
    @ObservedObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedEffects: Set<PageEffectType>
    @State private var intensity: Double
    
    init(entry: Entry, dataManager: DataManager) {
        self.entry = entry
        self.dataManager = dataManager
        _selectedEffects = State(initialValue: Set(entry.pageEffects.effects))
        _intensity = State(initialValue: entry.pageEffects.intensity)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Page Effects")
                        .font(.system(size: 20, weight: .semibold, design: .serif))
                    Text("Add realistic wear and damage to your page")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Done") { 
                    saveAndDismiss()
                }
                .keyboardShortcut(.return)
            }
            .padding()
            
            Divider()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Presets
                    VStack(alignment: .leading, spacing: 12) {
                        Text("PRESETS")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        
                        HStack(spacing: 12) {
                            PresetButton(title: "Clean", icon: "sparkles", isSelected: selectedEffects.isEmpty) {
                                selectedEffects.removeAll()
                                intensity = 0.5
                            }
                            
                            PresetButton(title: "Vintage", icon: "clock", isSelected: false) {
                                selectedEffects = Set(PageEffects.vintage.effects)
                                intensity = PageEffects.vintage.intensity
                            }
                            
                            PresetButton(title: "Damaged", icon: "drop.fill", isSelected: false) {
                                selectedEffects = Set(PageEffects.damaged.effects)
                                intensity = PageEffects.damaged.intensity
                            }
                            
                            PresetButton(title: "Horror", icon: "flame", isSelected: false) {
                                selectedEffects = Set(PageEffects.horror.effects)
                                intensity = PageEffects.horror.intensity
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    Divider()
                    
                    // Intensity slider
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("INTENSITY")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(Int(intensity * 100))%")
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                        
                        Slider(value: $intensity, in: 0.1...1.0)
                            .tint(.accentColor)
                    }
                    .padding(.horizontal)
                    
                    Divider()
                    
                    // Effects grid
                    VStack(alignment: .leading, spacing: 12) {
                        Text("EFFECTS")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                        
                        // Aging & Wear
                        EffectCategory(title: "Aging & Wear") {
                            EffectToggle(effect: .dust, isSelected: selectedEffects.contains(.dust)) {
                                toggleEffect(.dust)
                            }
                            EffectToggle(effect: .aged, isSelected: selectedEffects.contains(.aged)) {
                                toggleEffect(.aged)
                            }
                            EffectToggle(effect: .faded, isSelected: selectedEffects.contains(.faded)) {
                                toggleEffect(.faded)
                            }
                            EffectToggle(effect: .crumpled, isSelected: selectedEffects.contains(.crumpled)) {
                                toggleEffect(.crumpled)
                            }
                        }
                        
                        // Water & Stains
                        EffectCategory(title: "Stains & Spills") {
                            EffectToggle(effect: .waterDamage, isSelected: selectedEffects.contains(.waterDamage)) {
                                toggleEffect(.waterDamage)
                            }
                            EffectToggle(effect: .coffeeStain, isSelected: selectedEffects.contains(.coffeeStain)) {
                                toggleEffect(.coffeeStain)
                            }
                            EffectToggle(effect: .inkSmudge, isSelected: selectedEffects.contains(.inkSmudge)) {
                                toggleEffect(.inkSmudge)
                            }
                            EffectToggle(effect: .moldSpots, isSelected: selectedEffects.contains(.moldSpots)) {
                                toggleEffect(.moldSpots)
                            }
                        }
                        
                        // Physical Damage
                        EffectCategory(title: "Physical Damage") {
                            EffectToggle(effect: .tearLeft, isSelected: selectedEffects.contains(.tearLeft)) {
                                toggleEffect(.tearLeft)
                            }
                            EffectToggle(effect: .tearRight, isSelected: selectedEffects.contains(.tearRight)) {
                                toggleEffect(.tearRight)
                            }
                            EffectToggle(effect: .tearCorner, isSelected: selectedEffects.contains(.tearCorner)) {
                                toggleEffect(.tearCorner)
                            }
                            EffectToggle(effect: .burned, isSelected: selectedEffects.contains(.burned)) {
                                toggleEffect(.burned)
                            }
                        }
                        
                        // Special
                        EffectCategory(title: "Special") {
                            EffectToggle(effect: .bloodStain, isSelected: selectedEffects.contains(.bloodStain)) {
                                toggleEffect(.bloodStain)
                            }
                        }
                    }
                    
                    Spacer(minLength: 20)
                }
                .padding(.vertical)
            }
        }
        .frame(width: 420, height: 600)
    }
    
    private func toggleEffect(_ effect: PageEffectType) {
        if selectedEffects.contains(effect) {
            selectedEffects.remove(effect)
        } else {
            selectedEffects.insert(effect)
        }
    }
    
    private func saveAndDismiss() {
        let effects = PageEffects(effects: Array(selectedEffects), intensity: intensity)
        dataManager.updatePageEffects(entry, effects: effects)
        dismiss()
    }
}

struct PresetButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                Text(title)
                    .font(.system(size: 11))
            }
            .frame(width: 70, height: 60)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color.gray.opacity(0.1))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

struct EffectCategory<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.primary)
                .padding(.horizontal)
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 8) {
                content
            }
            .padding(.horizontal)
        }
    }
}

struct EffectToggle: View {
    let effect: PageEffectType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: effect.icon)
                    .font(.system(size: 12))
                    .foregroundStyle(effect.color)
                Text(effect.rawValue)
                    .font(.system(size: 11))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .padding(.horizontal, 8)
            .background(isSelected ? effect.color.opacity(0.15) : Color.gray.opacity(0.08))
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(isSelected ? effect.color : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}
