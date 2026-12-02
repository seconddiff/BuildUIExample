import XCTest

final class SyncUITests: XCTestCase {
    @MainActor
    func testSyncShowsTheBanner() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Capitals'")).firstMatch
            .waitForExistence(timeout: 5), "the list loads")

        app.buttons["Sync"].tap()
        XCTAssertTrue(app.staticTexts["Syncing…"].waitForExistence(timeout: 2))

        // The live sync sometimes fails on purpose.
        let ended = app.staticTexts
            .matching(NSPredicate(format: "label IN %@", ["Synced", "You seem to be offline."]))
            .firstMatch
        XCTAssertTrue(ended.waitForExistence(timeout: 5), "the sync ends")
        XCTAssertTrue(ended.waitForNonExistence(timeout: 5), "the banner hides")
    }
}
