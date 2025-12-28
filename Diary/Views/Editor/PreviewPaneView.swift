import SwiftUI

struct PreviewPaneView: View {
    @ObservedObject var viewModel: EditorViewModel
    
    var body: some View {
        ZStack {
            // Elegant background with subtle pattern
            LinearGradient(
                colors: [
                    Color(nsColor: .controlBackgroundColor),
                    Color(nsColor: .controlBackgroundColor).opacity(0.9)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            if let image = viewModel.previewImage {
                ScrollView([.horizontal, .vertical]) {
                    VStack(spacing: 16) {
                        // Preview title
                        HStack {
                            Image(systemName: "doc.text.image")
                                .font(.system(size: 12))
                            Text("Preview")
                                .font(.system(size: 13, weight: .medium, design: .serif))
                            Spacer()
                            Text("Tap to zoom")
                                .font(.system(size: 11, design: .serif))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.horizontal, 40)
                        .foregroundStyle(.secondary)
                        
                        // Page with elegant shadow and border
                        Image(nsImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxWidth: 800)
                            .overlay(
                                Rectangle()
                                    .stroke(Color.black.opacity(0.1), lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
                            .shadow(color: .black.opacity(0.08), radius: 5, x: 0, y: 2)
                            .padding(20)
                    }
                    .padding(.vertical, 40)
                }
            } else if viewModel.isRendering {
                VStack(spacing: 16) {
                    ProgressView()
                        .controlSize(.large)
                        .scaleEffect(1.2)
                    Text("Rendering handwriting...")
                        .font(.system(size: 14, design: .serif))
                        .foregroundStyle(.secondary)
                }
            } else if viewModel.text.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "book.pages")
                        .font(.system(size: 64))
                        .foregroundStyle(.secondary.opacity(0.4))
                        .symbolEffect(.pulse.byLayer)
                    
                    VStack(spacing: 8) {
                        Text("Your handwritten page")
                            .font(.system(size: 18, weight: .light, design: .serif))
                        Text("will appear here")
                            .font(.system(size: 16, design: .serif))
                            .foregroundStyle(.secondary)
                    }
                    
                    Text("Start writing to see the magic ✍️")
                        .font(.system(size: 13, design: .serif))
                        .foregroundStyle(.tertiary)
                        .padding(.top, 8)
                }
                .padding(40)
            } else {
                VStack(spacing: 12) {
                    ProgressView()
                        .controlSize(.regular)
                    Text("Preparing preview...")
                        .font(.system(size: 13, design: .serif))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
