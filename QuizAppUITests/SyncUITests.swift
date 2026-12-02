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
        let synced = app.staticTexts["Synced"]
        let failed = app.staticTexts["You seem to be offline."]
        let ended = NSPredicate { _, _ in synced.exists || failed.exists }
        wait(for: [XCTNSPredicateExpectation(predicate: ended, object: nil)], timeout: 5)

        let hidden = NSPredicate { _, _ in !synced.exists && !failed.exists }
        wait(for: [XCTNSPredicateExpectation(predicate: hidden, object: nil)], timeout: 5)
    }
}
