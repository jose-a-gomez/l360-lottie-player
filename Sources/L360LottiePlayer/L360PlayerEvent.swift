import Foundation

/// Events emitted by the L360 Lottie player during animation playback.
public enum L360PlayerEvent {
    case play
    case pause
    case stop
    case complete
    case loop(count: Int)
    case frame(number: Float)
    case load
    case loadError
    case render
}

/// Protocol for observing L360 Lottie player events.
public protocol L360PlayerObserver: AnyObject {
    func onEvent(_ event: L360PlayerEvent)
}
