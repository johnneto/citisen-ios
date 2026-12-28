import CoreLocation
import XCTest

final class MapNavigationTests: XCTestCase {
    @MainActor
    func testMapControlsAndSearch() {
        continueAfterFailure = false
        let app = XCUIApplication()
        let device = XCUIDevice.shared
        let previous = device.location
        defer { device.location = previous }
        device.location = XCUILocation(location: CLLocation(latitude: 59.437, longitude: 24.754))
        app.launchArguments = ["-citisen-map-tests"]
        app.launch()
        let nearMe = app.buttons["Center on my location"]
        XCTAssertTrue(nearMe.wait(for: \.isHittable, toEqual: true, timeout: 12))
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Map and travel modes"
        screenshot.lifetime = .keepAlways
        add(screenshot)
        nearMe.tap()
        let modes = app.tabBars.firstMatch.buttons
        XCTAssertEqual(modes.count, 5)
        for index in [0, 1, 3, 4, 2] {
            let mode = modes.element(boundBy: index)
            mode.tap()
            XCTAssertTrue(mode.wait(for: \.isSelected, toEqual: true, timeout: 3))
            XCTAssertTrue(nearMe.isHittable)
        }
        app.buttons["Search"].tap()
        XCTAssertTrue(app.textFields["Search places or cities"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLongPressOpensModePicker() {
        let app = XCUIApplication()
        app.launchArguments = ["-citisen-map-tests"]
        app.launch()
        let first = app.tabBars.firstMatch.buttons.element(boundBy: 0)
        XCTAssertTrue(first.wait(for: \.isHittable, toEqual: true, timeout: 12))
        first.press(forDuration: 0.8)
        XCTAssertTrue(app.navigationBars["Choose a mode"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSavedGrouping() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-citisen-map-tests"]
        app.launch()
        let menu = app.buttons["Open menu"]
        XCTAssertTrue(menu.wait(for: \.isHittable, toEqual: true, timeout: 12))
        menu.tap()
        let saved = app.buttons["Saved"]
        XCTAssertTrue(saved.wait(for: \.isHittable, toEqual: true, timeout: 5))
        saved.tap()
        XCTAssertTrue(app.buttons["Country"].waitForExistence(timeout: 5))
        for group in ["City", "Type", "All", "Country"] {
            app.buttons[group].tap()
            XCTAssertTrue(app.buttons[group].isSelected)
        }
        app.buttons["Back"].tap()
        XCTAssertTrue(menu.waitForExistence(timeout: 5))
    }
}
