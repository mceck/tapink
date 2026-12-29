import XCTest
import AppKit
@testable import TapInkKit

final class DrawSessionCoordinatorTests: XCTestCase {
    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: "brushColorComponents")
        UserDefaults.standard.removeObject(forKey: "shapeFillColorComponents")
        super.tearDown()
    }

    func testNextFillColorCyclesThroughPaletteAndBackToNoFill() {
        let coordinator = DrawSessionCoordinator()
        coordinator.setShape(.rectangle)
        coordinator.setFillColor(NSColor(srgbRed: 0, green: 0, blue: 0, alpha: 0))
        for color in ToolState.colorPalette + [.clear] {
            coordinator.selectNextFillColor()
            XCTAssertEqual(coordinator.toolState.fillColor, color)
        }
    }

    func testNextFillColorIsIgnoredOutsideShapeTool() {
        let coordinator = DrawSessionCoordinator()
        coordinator.setFillColor(.systemRed)
        coordinator.selectNextFillColor()
        XCTAssertEqual(coordinator.toolState.fillColor, .systemRed)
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
