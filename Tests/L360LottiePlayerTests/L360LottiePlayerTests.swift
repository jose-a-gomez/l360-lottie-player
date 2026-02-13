import XCTest
@testable import L360LottiePlayer

final class L360LottiePlayerTests: XCTestCase {
    func testDefaultConfig() {
        let config = L360PlayerConfig()
        XCTAssertTrue(config.autoplay)
        XCTAssertTrue(config.loop)
        XCTAssertEqual(config.speed, 1.0)
        XCTAssertTrue(config.useFrameInterpolation)
    }

    func testCustomConfig() {
        let config = L360PlayerConfig(autoplay: false, loop: false, speed: 2.0, useFrameInterpolation: false)
        XCTAssertFalse(config.autoplay)
        XCTAssertFalse(config.loop)
        XCTAssertEqual(config.speed, 2.0)
        XCTAssertFalse(config.useFrameInterpolation)
    }

    func testConfigConversion() {
        let config = L360PlayerConfig(autoplay: true, loop: false, speed: 1.5)
        let dotConfig = config.toDotLottieConfig()
        XCTAssertEqual(dotConfig.autoplay, true)
        XCTAssertEqual(dotConfig.loop, false)
        XCTAssertEqual(dotConfig.speed, 1.5)
    }

    func testPlayerInitFromJSON() {
        let minimalJSON = "{}"
        let player = L360LottiePlayer(source: .json(minimalJSON))
        XCTAssertNotNil(player.animation)
    }
}
