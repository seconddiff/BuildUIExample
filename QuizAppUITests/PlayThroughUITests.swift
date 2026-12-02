import XCTest

/// Taps through the app on a simulator: what unit tests cannot see, such as SwiftUI rebuilding
/// screens and the router's navigation actually showing.
final class PlayThroughUITests: XCTestCase {
    @MainActor
    func testPlayAQuizThenPlayAgain() {
        let app = XCUIApplication()
        app.launch()

        // The row reads "Capitals, 2 questions".
        let capitals = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Capitals'")).firstMatch
        XCTAssertTrue(capitals.waitForExistence(timeout: 5), "the list loads\n\(app.debugDescription)")
        capitals.tap()

        app.buttons["Paris"].tap()   // right
        app.buttons["Kyoto"].tap()   // wrong, and the last question

        XCTAssertTrue(app.staticTexts["1 of 2"].waitForExistence(timeout: 2), "results replace the quiz")
        XCTAssertTrue(app.staticTexts["Well done."].exists)

        app.buttons["Play again"].tap()
        XCTAssertTrue(app.staticTexts["Capital of France?"].waitForExistence(timeout: 2), "a fresh quiz")

        app.buttons["Quit"].tap()
        XCTAssertTrue(capitals.waitForExistence(timeout: 2), "back to the list, which kept its quizzes")
    }
}
