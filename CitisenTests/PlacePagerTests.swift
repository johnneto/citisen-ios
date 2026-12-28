import XCTest
@testable import Citisen

final class PlacePagerTests: XCTestCase {
    @MainActor
    func testMapKeepsFirstOccurrenceAndSelectedPage() {
        let router = AppRouter()
        let first = UUID()
        let selected = UUID()
        let last = UUID()

        router.openPOI(selected, in: [first, selected, first, last, selected])

        XCTAssertEqual(router.poiPlaceIds, [first, selected, last])
        XCTAssertEqual(router.poiSelectedId, selected)
    }

    @MainActor
    func testSheetPrependsMissingSelectionOnce() {
        let router = AppRouter()
        let saved = UUID()
        let searched = UUID()

        router.openPOIFromSheet(searched, in: [saved, saved])

        XCTAssertEqual(router.poiPlaceIds, [searched, saved])
        XCTAssertEqual(router.poiSelectedId, searched)
    }

    @MainActor
    func testEmptyListStillOpensSelectedPlace() {
        let router = AppRouter()
        let selected = UUID()

        router.openPOI(selected, in: [])

        XCTAssertEqual(router.poiPlaceIds, [selected])
        XCTAssertEqual(router.poiSelectedId, selected)
    }
}
