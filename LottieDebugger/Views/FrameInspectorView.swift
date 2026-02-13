import SwiftUI

struct FrameInspectorView: View {
    @EnvironmentObject var viewModel: LottieViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("File") {
                    InfoRow(label: "File Name", value: viewModel.fileName)
                    InfoRow(label: "Animation Name", value: viewModel.animationName.isEmpty ? "-" : viewModel.animationName)
                    InfoRow(label: "Lottie Version", value: viewModel.lottieVersion.isEmpty ? "-" : viewModel.lottieVersion)
                    if let data = viewModel.animationData {
                        InfoRow(label: "File Size", value: ByteCountFormatter.string(fromByteCount: Int64(data.count), countStyle: .file))
                    }
                }

                Section("Canvas") {
                    InfoRow(label: "Width", value: String(format: "%.0f px", viewModel.animationWidth))
                    InfoRow(label: "Height", value: String(format: "%.0f px", viewModel.animationHeight))
                    InfoRow(label: "Aspect Ratio", value: aspectRatioString)
                }

                Section("Timing") {
                    InfoRow(label: "Frame Rate", value: String(format: "%.0f fps", viewModel.fps))
                    InfoRow(label: "Total Frames", value: String(format: "%.0f", viewModel.totalFrames))
                    InfoRow(label: "Duration", value: String(format: "%.2f s", viewModel.duration))
                }

                Section("Playback") {
                    InfoRow(label: "Current Frame", value: String(format: "%.1f", viewModel.currentFrame))
                    InfoRow(label: "Progress", value: String(format: "%.1f%%", viewModel.progress * 100))
                    InfoRow(label: "Speed", value: String(format: "%.2gx", viewModel.speed))
                    InfoRow(label: "Loop", value: viewModel.loopEnabled ? "Enabled" : "Disabled")
                    InfoRow(label: "State", value: viewModel.isPlaying ? "Playing" : "Paused")
                }

                Section("Structure") {
                    InfoRow(label: "Layer Count", value: "\(viewModel.layers.count)")
                    InfoRow(label: "Marker Count", value: "\(viewModel.markers.count)")
                }

                if !viewModel.markers.isEmpty {
                    Section("Markers") {
                        ForEach(viewModel.markers) { marker in
                            HStack {
                                Image(systemName: "bookmark.fill")
                                    .foregroundColor(.orange)
                                    .font(.caption)
                                Text(marker.name)
                                Spacer()
                                Text(String(format: "Frame %.0f", marker.frame))
                                    .foregroundColor(.secondary)
                                    .font(.caption.monospaced())
                            }
                        }
                    }
                }
            }
            .navigationTitle("Inspector")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var aspectRatioString: String {
        guard viewModel.animationWidth > 0, viewModel.animationHeight > 0 else { return "-" }
        let ratio = viewModel.animationWidth / viewModel.animationHeight
        return String(format: "%.2f:1", ratio)
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.body.monospaced())
        }
    }
}
