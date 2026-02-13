import SwiftUI

struct AnimationPlayerView: View {
    @EnvironmentObject var viewModel: LottieViewModel
    @StateObject private var perfMonitor = PerformanceMonitor()

    private let speeds: [CGFloat] = [0.25, 0.5, 1.0, 1.5, 2.0]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Animation display
                ZStack {
                    Color(.systemGroupedBackground)

                    if viewModel.animationData != nil {
                        LottieViewRepresentable(viewModel: viewModel)
                            .aspectRatio(
                                viewModel.animationWidth > 0 && viewModel.animationHeight > 0
                                    ? viewModel.animationWidth / viewModel.animationHeight
                                    : 1,
                                contentMode: .fit
                            )
                            .padding()
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "doc.badge.plus")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary)
                            Text("No animation loaded")
                                .foregroundColor(.secondary)
                            Text("Use + to import a Lottie file")
                                .font(.caption)
                                .foregroundColor(.tertiary)
                        }
                    }

                    // FPS overlay
                    if viewModel.isPlaying {
                        VStack {
                            HStack {
                                Spacer()
                                Text(String(format: "%.0f FPS", perfMonitor.currentFPS))
                                    .font(.caption.monospaced())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.ultraThinMaterial)
                                    .cornerRadius(6)
                                    .padding(8)
                            }
                            Spacer()
                        }
                    }
                }
                .frame(maxHeight: .infinity)

                Divider()

                // Controls panel
                VStack(spacing: 12) {
                    // Frame info
                    HStack {
                        Text(String(format: "Frame %.0f / %.0f", viewModel.currentFrame, viewModel.totalFrames))
                            .font(.caption.monospaced())
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(String(format: "%.1f%%", viewModel.progress * 100))
                            .font(.caption.monospaced())
                            .foregroundColor(.secondary)
                    }

                    // Progress slider
                    Slider(
                        value: $viewModel.progress,
                        in: 0...1,
                        onEditingChanged: { editing in
                            viewModel.isScrubbing = editing
                            if editing {
                                viewModel.isPlaying = false
                            }
                        }
                    )

                    // Playback controls
                    HStack(spacing: 24) {
                        // Stop
                        Button {
                            viewModel.stop()
                        } label: {
                            Image(systemName: "stop.fill")
                                .font(.title2)
                        }

                        // Play / Pause
                        Button {
                            viewModel.isPlaying.toggle()
                            if viewModel.isPlaying {
                                perfMonitor.start()
                            } else {
                                perfMonitor.stop()
                            }
                        } label: {
                            Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                                .font(.title)
                        }

                        // Loop toggle
                        Button {
                            viewModel.loopEnabled.toggle()
                        } label: {
                            Image(systemName: viewModel.loopEnabled ? "repeat" : "repeat.1")
                                .font(.title2)
                                .foregroundColor(viewModel.loopEnabled ? .accentColor : .secondary)
                        }
                    }

                    // Speed controls
                    HStack {
                        Text("Speed:")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        ForEach(speeds, id: \.self) { speed in
                            Button {
                                viewModel.speed = speed
                            } label: {
                                Text(speed == 1.0 ? "1x" : String(format: "%.2gx", speed))
                                    .font(.caption.weight(viewModel.speed == speed ? .bold : .regular))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(viewModel.speed == speed ? Color.accentColor.opacity(0.2) : Color.clear)
                                    .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
            }
            .navigationTitle("Lottie Debugger")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
