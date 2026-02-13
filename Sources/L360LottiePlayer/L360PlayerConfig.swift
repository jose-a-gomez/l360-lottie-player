import Foundation
import DotLottie

/// Configuration for an L360 Lottie animation player.
public struct L360PlayerConfig {
    /// Whether the animation should start playing automatically.
    public var autoplay: Bool

    /// Whether the animation should loop.
    public var loop: Bool

    /// Playback speed multiplier. 1.0 is normal speed.
    public var speed: Float

    /// Whether to use frame interpolation for smoother playback.
    public var useFrameInterpolation: Bool

    public init(
        autoplay: Bool = true,
        loop: Bool = true,
        speed: Float = 1.0,
        useFrameInterpolation: Bool = true
    ) {
        self.autoplay = autoplay
        self.loop = loop
        self.speed = speed
        self.useFrameInterpolation = useFrameInterpolation
    }

    /// Converts to the underlying DotLottie AnimationConfig.
    func toDotLottieConfig() -> AnimationConfig {
        AnimationConfig(
            autoplay: autoplay,
            loop: loop,
            speed: speed,
            useFrameInterpolation: useFrameInterpolation
        )
    }
}
