import XCTest
import AppKit
@testable import TapInkKit

final class DrawSessionCoordinatorTests: XCTestCase {
    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: "brushColorComponents")
        super.tearDown()
    }

    func testToggleBlurRestoresPreviousColor() {
        let coordinator = DrawSessionCoordinator()
        coordinator.setColor(.systemRed)
        coordinator.toggleBlurColor()
        XCTAssertEqual(coordinator.toolState.color, .blur)
        coordinator.toggleBlurColor()
        XCTAssertEqual(coordinator.toolState.color, .systemRed)
    }

    func testToggleBlurRestoresPreviousColorWhenBlurWasPickedFromPalette() {
        let coordinator = DrawSessionCoordinator()
        coordinator.setColor(.systemGreen)
        coordinator.setColor(.blur)
        coordinator.setColor(.blur)
        coordinator.toggleBlurColor()
        XCTAssertEqual(coordinator.toolState.color, .systemGreen)
    }
}
