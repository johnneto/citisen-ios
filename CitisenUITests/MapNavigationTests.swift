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
        let modes = app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", " mode"))
        XCTAssertEqual(modes.count, 5)
        let selected = modes.allElementsBoundByIndex.first { $0.isSelected }
        XCTAssertNotNil(selected)
        let other = modes.allElementsBoundByIndex.first { !$0.isSelected }
        other?.tap()
        XCTAssertTrue(other?.isSelected == true)
        selected?.tap()
        app.buttons["Search"].tap()
        XCTAssertTrue(app.textFields["Search places or cities"].waitForExistence(timeout: 5))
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
