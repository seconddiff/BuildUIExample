import XCTest

final class CreateQuizUITests: XCTestCase {
    @MainActor
    func testCreateAQuizAndSeeItInTheList() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Capitals'")).firstMatch
            .waitForExistence(timeout: 5), "the list loads")

        app.buttons["New Quiz"].tap()
        let title = app.textFields["Title"]
        XCTAssertTrue(title.waitForExistence(timeout: 2))
        title.tap()
        title.typeText("Europe")
        app.buttons["Next"].tap()

        let question = app.textFields["Question"]
        XCTAssertTrue(question.waitForExistence(timeout: 2))
        XCTAssertTrue(app.navigationBars["Europe"].exists, "step 2 reads the title from the shared draft")
        question.tap()
        question.typeText("Capital of Italy?")
        for (index, answer) in ["Rome", "Milan", "Turin"].enumerated() {
            let field = app.textFields["Answer \(index + 1)"]
            field.tap()
            field.typeText(answer)
        }
        app.buttons["Add question"].tap()
        XCTAssertTrue(app.staticTexts["Capital of Italy?"].waitForExistence(timeout: 2))

        // Counted, not matched by title: newer iOS versions may show the back button without one.
        let bar = app.navigationBars["Europe"]
        XCTAssertEqual(bar.buttons.count, 2, "back and Save before saving")
        app.buttons["Save"].tap()
        XCTAssertEqual(bar.buttons.count, 0, "no going back mid-save, and Save shows progress")
        let europe = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Europe'")).firstMatch
        XCTAssertTrue(europe.waitForExistence(timeout: 5), "the sheet closes and the list shows the new quiz")
    }
}
