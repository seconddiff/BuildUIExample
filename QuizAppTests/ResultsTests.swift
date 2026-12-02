import BuildUI
import BuildUITesting
import Testing
@testable import QuizApp

@MainActor
struct ResultsTests {
    @Test func message() {
        #expect(Results.State(quizID: 1, score: 2, total: 2).message == "Perfect!")
        #expect(Results.State(quizID: 1, score: 1, total: 2).message == "Well done.")
        #expect(Results.State(quizID: 1, score: 0, total: 2).message == "Better luck next time.")
    }

    @Test func playAgain() async {
        let results = TestViewStateProvider(of: Results(), initialState: .init(quizID: 1, score: 1, total: 2))
        await results.trigger(.playAgainTapped)
        results.receiveNavigation(to: .quiz(id: 1))
        await results.finish()
    }

    @Test func done() async {
        let results = TestViewStateProvider(of: Results(), initialState: .init(quizID: 1, score: 1, total: 2))
        await results.trigger(.doneTapped)
        results.receiveNavigation(to: .previousScreen)
        await results.finish()
    }
}
