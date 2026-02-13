import Foundation
import DotLottie
import Combine

/// Source for loading a Lottie animation.
public enum L360AnimationSource {
    /// Load from a `.lottie` or `.json` file in the given bundle.
    case bundle(name: String, bundle: Bundle = .main)
    /// Load from a remote URL (`.lottie` or `.json`).
    case url(String)
    /// Load from a raw JSON animation string.
    case json(String)
    /// Load from raw `.lottie` data.
    case dotLottieData(Data)
}

/// Wraps the DotLottie engine to play Lottie animations.
///
/// Create an instance with an animation source and optional configuration,
/// then use ``swiftUIView()`` or ``uiView()`` to embed it in your view hierarchy.
public final class L360LottiePlayer: ObservableObject {

    /// The underlying DotLottie animation instance.
    public let animation: DotLottieAnimation

    /// Configuration used to create this player.
    public let config: L360PlayerConfig

    private var observers: [ObserverBridge] = []

    // MARK: - Initializers

    /// Create a player from an animation source.
    public init(source: L360AnimationSource, config: L360PlayerConfig = L360PlayerConfig()) {
        self.config = config
        let dotConfig = config.toDotLottieConfig()

        switch source {
        case .bundle(let name, let bundle):
            self.animation = DotLottieAnimation(fileName: name, bundle: bundle, config: dotConfig)
        case .url(let urlString):
            self.animation = DotLottieAnimation(webURL: urlString, config: dotConfig)
        case .json(let jsonString):
            self.animation = DotLottieAnimation(animationData: jsonString, config: dotConfig)
        case .dotLottieData(let data):
            self.animation = DotLottieAnimation(dotLottieData: data, config: dotConfig)
        }
    }

    /// Create a player wrapping an existing `DotLottieAnimation`.
    public init(animation: DotLottieAnimation, config: L360PlayerConfig = L360PlayerConfig()) {
        self.config = config
        self.animation = animation
    }

    // MARK: - Playback Controls

    @discardableResult
    public func play() -> Bool {
        animation.play()
    }

    @discardableResult
    public func play(fromFrame frame: Float) -> Bool {
        animation.play(fromFrame: frame)
    }

    @discardableResult
    public func play(fromProgress progress: Float) -> Bool {
        animation.play(fromProgress: progress)
    }

    @discardableResult
    public func pause() -> Bool {
        animation.pause()
    }

    @discardableResult
    public func stop() -> Bool {
        animation.stop()
    }

    // MARK: - State Queries

    public var isPlaying: Bool { animation.isPlaying() }
    public var isPaused: Bool { animation.isPaused() }
    public var isStopped: Bool { animation.isStopped() }
    public var isLoaded: Bool { animation.isLoaded() }

    // MARK: - Frame & Progress

    public var currentFrame: Float { animation.currentFrame() }
    public var totalFrames: Float { animation.totalFrames() }
    public var currentProgress: Float { animation.currentProgress() }
    public var duration: Float { animation.duration() }

    @discardableResult
    public func setFrame(_ frame: Float) -> Bool {
        animation.setFrame(frame: frame)
    }

    @discardableResult
    public func setProgress(_ progress: Float) -> Bool {
        animation.setProgress(progress: progress)
    }

    // MARK: - Configuration

    public var speed: Float {
        get { animation.speed() }
        set { animation.setSpeed(speed: newValue) }
    }

    public var loop: Bool {
        get { animation.loop() }
        set { animation.setLoop(loop: newValue) }
    }

    public func setMode(_ mode: Mode) {
        animation.setMode(mode: mode)
    }

    public func setSegments(from: Float, to: Float) {
        animation.setSegments(segments: (from, to))
    }

    // MARK: - Theme

    @discardableResult
    public func setTheme(_ themeId: String) -> Bool {
        animation.setTheme(themeId)
    }

    @discardableResult
    public func resetTheme() -> Bool {
        animation.resetTheme()
    }

    // MARK: - Manifest & Markers

    public var manifest: Manifest? { animation.manifest() }
    public var markers: [Marker] { animation.markers() }

    // MARK: - Observation

    /// Subscribe an observer to receive player events.
    public func subscribe(observer: L360PlayerObserver) {
        let bridge = ObserverBridge(observer: observer)
        observers.append(bridge)
        animation.subscribe(observer: bridge)
    }

    /// Remove a previously subscribed observer.
    public func unsubscribe(observer: L360PlayerObserver) {
        guard let index = observers.firstIndex(where: { $0.observer === observer }) else { return }
        let bridge = observers.remove(at: index)
        animation.unsubscribe(observer: bridge)
    }
}

// MARK: - Observer Bridge

/// Bridges the DotLottie `Observer` protocol to `L360PlayerObserver`.
private final class ObserverBridge: Observer {
    weak var observer: L360PlayerObserver?

    init(observer: L360PlayerObserver) {
        self.observer = observer
    }

    func onPlay() { observer?.onEvent(.play) }
    func onPause() { observer?.onEvent(.pause) }
    func onStop() { observer?.onEvent(.stop) }
    func onComplete() { observer?.onEvent(.complete) }
    func onLoop(loopCount: UInt32) { observer?.onEvent(.loop(count: Int(loopCount))) }
    func onFrame(frameNo: Float) { observer?.onEvent(.frame(number: frameNo)) }
    func onLoad() { observer?.onEvent(.load) }
    func onLoadError() { observer?.onEvent(.loadError) }
    func onRender(frameNo: Float) { observer?.onEvent(.render) }
}
