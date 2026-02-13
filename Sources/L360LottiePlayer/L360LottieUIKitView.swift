#if canImport(UIKit)
import UIKit
import DotLottie

/// A UIKit view that displays a Lottie animation using the DotLottie engine.
///
/// Usage:
/// ```swift
/// let playerView = L360LottieUIKitView(
///     source: .url("https://example.com/animation.lottie"),
///     config: L360PlayerConfig(autoplay: true, loop: true)
/// )
/// view.addSubview(playerView)
/// ```
public final class L360LottieUIKitView: UIView {

    /// The underlying player.
    public let player: L360LottiePlayer

    /// The DotLottie UIKit view used for rendering.
    private let dotLottieView: DotLottiePlayerUIView

    /// Create a view from an animation source and config.
    public init(
        source: L360AnimationSource,
        config: L360PlayerConfig = L360PlayerConfig(),
        frame: CGRect = .zero
    ) {
        self.player = L360LottiePlayer(source: source, config: config)
        self.dotLottieView = DotLottiePlayerUIView(
            dotLottieAnimation: player.animation,
            config: config.toDotLottieConfig()
        )
        super.init(frame: frame)
        setupView()
    }

    /// Create a view from an existing player.
    public init(player: L360LottiePlayer, frame: CGRect = .zero) {
        self.player = player
        self.dotLottieView = DotLottiePlayerUIView(
            dotLottieAnimation: player.animation,
            config: player.config.toDotLottieConfig()
        )
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported. Use init(source:config:frame:) instead.")
    }

    private func setupView() {
        dotLottieView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(dotLottieView)
        NSLayoutConstraint.activate([
            dotLottieView.leadingAnchor.constraint(equalTo: leadingAnchor),
            dotLottieView.trailingAnchor.constraint(equalTo: trailingAnchor),
            dotLottieView.topAnchor.constraint(equalTo: topAnchor),
            dotLottieView.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    // MARK: - Playback Forwarding

    @discardableResult
    public func play() -> Bool { dotLottieView.play() }

    @discardableResult
    public func pause() -> Bool { dotLottieView.pause() }

    @discardableResult
    public func stop() -> Bool { dotLottieView.stop() }

    public var isAnimationPlaying: Bool { dotLottieView.isAnimationPlaying }
    public var isAnimationPaused: Bool { dotLottieView.isAnimationPaused }

    public var loopMode: DotLottieLoopMode {
        get { dotLottieView.loopMode }
        set { dotLottieView.loopMode = newValue }
    }

    public var animationSpeed: CGFloat {
        get { dotLottieView.animationSpeed }
        set { dotLottieView.animationSpeed = newValue }
    }

    public var currentProgress: CGFloat {
        get { dotLottieView.currentProgress }
        set { dotLottieView.currentProgress = newValue }
    }

    public var currentFrame: CGFloat {
        get { dotLottieView.currentFrame }
        set { dotLottieView.currentFrame = newValue }
    }

    public var totalFrames: CGFloat { dotLottieView.totalFrames }
    public var duration: TimeInterval { dotLottieView.duration }
}
#endif
