import SwiftUI
import DotLottie

/// A SwiftUI view that displays a Lottie animation using the DotLottie engine.
///
/// Usage:
/// ```swift
/// let player = L360LottiePlayer(
///     source: .bundle(name: "animation"),
///     config: L360PlayerConfig(autoplay: true, loop: true)
/// )
///
/// L360LottieSwiftUIView(player: player)
/// ```
@available(iOS 14.0, macOS 11.0, *)
public struct L360LottieSwiftUIView: View {
    @ObservedObject private var player: L360LottiePlayer

    public init(player: L360LottiePlayer) {
        self.player = player
    }

    public var body: some View {
        player.animation.view() as DotLottieView
    }
}

/// A SwiftUI view that uses DotLottiePlayerView with modifier-based configuration.
///
/// Supports async loading with a placeholder and chainable modifiers.
///
/// Usage:
/// ```swift
/// L360LottiePlayerSwiftUIView(animation: myPlayer.animation)
///     .looping()
///     .animationSpeed(1.5)
/// ```
@available(iOS 14.0, macOS 11.0, *)
public struct L360LottiePlayerSwiftUIView: View {
    private var playerView: DotLottiePlayerView<EmptyView>

    /// Create a view from an existing DotLottieAnimation.
    public init(animation: DotLottieAnimation?) {
        self.playerView = DotLottiePlayerView(animation: animation)
    }

    /// Create a view that asynchronously loads an animation.
    public init(_ loadAnimation: @escaping () async throws -> DotLottieAnimation?) {
        self.playerView = DotLottiePlayerView(loadAnimation)
    }

    public var body: some View {
        playerView
    }
}
