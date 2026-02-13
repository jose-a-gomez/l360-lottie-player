import SwiftUI
import Lottie

struct LottieViewRepresentable: UIViewRepresentable {
    @ObservedObject var viewModel: LottieViewModel

    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }

    func makeUIView(context: Context) -> LottieAnimationView {
        let animationView = LottieAnimationView()
        animationView.contentMode = .scaleAspectFit
        animationView.backgroundBehavior = .pauseAndRestore
        context.coordinator.animationView = animationView
        context.coordinator.setupDisplayLink()

        if let data = viewModel.animationData {
            context.coordinator.loadAnimation(data: data, into: animationView)
        }

        return animationView
    }

    func updateUIView(_ uiView: LottieAnimationView, context: Context) {
        let coordinator = context.coordinator

        // Load new animation if data changed
        if viewModel.needsReload, let data = viewModel.animationData {
            coordinator.loadAnimation(data: data, into: uiView)
            DispatchQueue.main.async {
                viewModel.needsReload = false
            }
        }

        // Handle play/pause
        if viewModel.isPlaying && !uiView.isAnimationPlaying {
            let loopMode: LottieLoopMode = viewModel.loopEnabled ? .loop : .playOnce
            uiView.play(fromProgress: viewModel.progress, toProgress: 1, loopMode: loopMode) { [weak viewModel] finished in
                if finished {
                    DispatchQueue.main.async {
                        viewModel?.isPlaying = false
                    }
                }
            }
        } else if !viewModel.isPlaying && uiView.isAnimationPlaying {
            uiView.pause()
        }

        // Handle scrubbing
        if viewModel.isScrubbing {
            uiView.currentProgress = viewModel.progress
        }

        // Update speed and loop
        uiView.animationSpeed = viewModel.speed
        uiView.loopMode = viewModel.loopEnabled ? .loop : .playOnce
    }

    // MARK: - Coordinator

    class Coordinator {
        var viewModel: LottieViewModel
        weak var animationView: LottieAnimationView?
        var displayLink: CADisplayLink?
        private var loadedDataHash: Int?

        init(viewModel: LottieViewModel) {
            self.viewModel = viewModel
        }

        func setupDisplayLink() {
            displayLink = CADisplayLink(target: self, selector: #selector(tick))
            displayLink?.add(to: .main, forMode: .common)
        }

        @objc func tick() {
            guard let av = animationView, av.isAnimationPlaying else { return }
            viewModel.currentFrame = av.realtimeAnimationFrame
            viewModel.progress = av.realtimeAnimationProgress
        }

        func loadAnimation(data: Data, into view: LottieAnimationView) {
            let hash = data.hashValue
            guard hash != loadedDataHash else { return }
            loadedDataHash = hash

            // Write to temp file and load via filepath for maximum compatibility
            let tempFile = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString + ".json")
            do {
                try data.write(to: tempFile)
                if let animation = LottieAnimation.filepath(tempFile.path) {
                    view.animation = animation
                    DispatchQueue.main.async { [weak self] in
                        self?.viewModel.totalFrames = animation.endFrame - animation.startFrame
                        self?.viewModel.duration = animation.duration
                        self?.viewModel.fps = CGFloat(animation.framerate)
                    }
                } else {
                    viewModel.addError("Lottie failed to parse animation file")
                }
                try? FileManager.default.removeItem(at: tempFile)
            } catch {
                viewModel.addError("Failed to load animation: \(error.localizedDescription)")
            }
        }

        deinit {
            displayLink?.invalidate()
        }
    }
}
