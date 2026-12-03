import BuildUITesting
import QuizKit
import Testing
@testable import PlayImplementation

@MainActor
struct PlayQuizTests {
    /// A quiz store that already has the sample quizzes.
    private func loadedStore() -> QuizStore {
        let store = QuizStore(api: .instant)
        store.quizzes.update { $0 = Quiz.samples }
        return store
    }

    @Test func playsToTheResults() async {
        let play = TestViewModel(of: PlayQuiz(), initialState: .init(quizID: 1)) {
            $0[QuizStore.self] = loadedStore()
            $0[Ticker.self] = .testValue
        }

        await play.trigger(.appeared) { $0.quiz = Quiz.samples[0] }
        await play.trigger(.answerTapped(1)) {   // Paris: right
            $0.score = 1
            $0.questionIndex = 1
        }
        await play.trigger(.answerTapped(2)) {   // Kyoto: wrong, and the last question
            $0.questionIndex = 2
        }
        play.receiveNavigation(to: .results(quizID: 1, score: 1, total: 2))

        await play.trigger(.answerTapped(0))   // a second tap while the results open: nothing
        await play.finish()   // the timer was stopped, and the results were asked for once
    }

    @Test func runningOutOfTimeMovesOn() async {
        let (ticks, tick) = AsyncStream<Void>.makeStream()
        let play = TestViewModel(of: PlayQuiz(), initialState: .init(quizID: 2)) {
            $0[QuizStore.self] = loadedStore()
            $0[Ticker.self] = Ticker(ticks: { ticks })
        }

        await play.trigger(.appeared) { $0.quiz = Quiz.samples[1] }
        for second in (1..<PlayQuiz.secondsPerQuestion).reversed() {
            tick.yield()
            await play.receive(.ticked) { $0.secondsLeft = second }
        }
        tick.yield()
        await play.receive(.ticked) {   // time's up on the only question
            $0.secondsLeft = 0
            $0.questionIndex = 1
        }
        play.receiveNavigation(to: .results(quizID: 2, score: 0, total: 1))
        await play.finish()
    }

    @Test func aQuizThatIsNotThereGoesBack() async {
        let play = TestViewModel(of: PlayQuiz(), initialState: .init(quizID: 99)) {
            $0[QuizStore.self] = loadedStore()
            $0[Ticker.self] = .testValue
        }
        await play.trigger(.appeared)
        play.receiveNavigation(to: .previousScreen)
        await play.finish()   // and no timer was started
    }

    @Test func quitting() async {
        let play = TestViewModel(of: PlayQuiz(), initialState: .init(quizID: 1)) {
            $0[QuizStore.self] = loadedStore()
            $0[Ticker.self] = .testValue
        }
        await play.trigger(.appeared) { $0.quiz = Quiz.samples[0] }
        await play.trigger(.quitTapped)
        play.receiveNavigation(to: .previousScreen)
        await play.finish()
    }

    @Test func eachQuestionGetsTheWholeTime() async {
        let (ticks, tick) = AsyncStream<Void>.makeStream()
        let play = TestViewModel(of: PlayQuiz(), initialState: .init(quizID: 1)) {
            $0[QuizStore.self] = loadedStore()
            $0[Ticker.self] = Ticker(ticks: { ticks })
        }

        await play.trigger(.appeared) { $0.quiz = Quiz.samples[0] }
        tick.yield()
        await play.receive(.ticked) { $0.secondsLeft = PlayQuiz.secondsPerQuestion - 1 }
        await play.trigger(.answerTapped(1)) {   // the next question starts with a full countdown
            $0.score = 1
            $0.questionIndex = 1
            $0.secondsLeft = PlayQuiz.secondsPerQuestion
        }

        await play.trigger(.quitTapped)
        play.receiveNavigation(to: .previousScreen)
        await play.finish()
    }

    @Test func aQuizWithNoQuestionsGoesBack() async {
        let empty = Quiz(id: 5, title: "Empty", questions: [])
        let store = QuizStore(api: .instant)
        store.quizzes.update { $0 = [empty] }
        let play = TestViewModel(of: PlayQuiz(), initialState: .init(quizID: 5)) {
            $0[QuizStore.self] = store
            $0[Ticker.self] = .testValue
        }

        await play.trigger(.appeared) { $0.quiz = empty }

        play.receiveNavigation(to: .previousScreen)
        await play.finish()   // and no timer was started
    }
}
