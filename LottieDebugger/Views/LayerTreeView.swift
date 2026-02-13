import SwiftUI

struct LayerTreeView: View {
    @EnvironmentObject var viewModel: LottieViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.layers.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "square.3.layers.3d.slash")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text("No layers")
                            .foregroundColor(.secondary)
                        Text("Load an animation to see its layer tree")
                            .font(.caption)
                            .foregroundColor(.tertiary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        Section("Layers (\(viewModel.layers.count))") {
                            ForEach(viewModel.layers) { layer in
                                LayerRow(layer: layer)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Layers")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct LayerRow: View {
    let layer: LottieLayerInfo
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Main row
            HStack(spacing: 8) {
                Image(systemName: layer.type.iconName)
                    .foregroundColor(colorForType(layer.type))
                    .frame(width: 20)

                VStack(alignment: .leading, spacing: 2) {
                    Text(layer.name)
                        .font(.body)

                    HStack(spacing: 8) {
                        Text(layer.type.rawValue)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(colorForType(layer.type).opacity(0.15))
                            .cornerRadius(4)

                        Text(String(format: "%.0f - %.0f", layer.inPoint, layer.outPoint))
                            .font(.caption2.monospaced())
                            .foregroundColor(.secondary)

                        if layer.shapeCount > 0 {
                            Text("\(layer.shapeCount) shapes")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Spacer()

                Text("#\(layer.index)")
                    .font(.caption.monospaced())
                    .foregroundColor(.tertiary)

                if !layer.children.isEmpty {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isExpanded.toggle()
                        }
                    } label: {
                        Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Children
            if isExpanded {
                ForEach(layer.children) { child in
                    LayerRow(layer: child)
                        .padding(.leading, 24)
                }
            }
        }
    }

    private func colorForType(_ type: LottieLayerInfo.LayerType) -> Color {
        switch type {
        case .precomp: return .purple
        case .solid: return .blue
        case .image: return .green
        case .null: return .gray
        case .shape: return .orange
        case .text: return .pink
        case .unknown: return .red
        }
    }
}
