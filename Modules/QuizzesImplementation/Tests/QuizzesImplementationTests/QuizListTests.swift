import BuildUITesting
import Testing
@testable import QuizzesImplementation
import QuizKit

@MainActor
struct QuizListTests {
    @Test func showsWhatIsInTheStore() async {
        let store = QuizStore(api: .instant)
        let list = TestViewModel(of: QuizList()) { $0[QuizStore.self] = store }

        await list.trigger(.appeared)
        await list.receive(.quizzesChanged([]))   // the store's value now
        store.quizzes.update { $0 = Quiz.samples }   // any screen could do this
        await list.receive(.quizzesChanged(Quiz.samples)) { $0.quizzes = Quiz.samples }

        list.close()
        await list.finish()
    }

    @Test func refreshingLoadsIntoTheStore() async {
        let store = QuizStore(api: .instant)
        let list = TestViewModel(of: QuizList()) { $0[QuizStore.self] = store }

        await list.trigger(.refreshRequested) { $0.isLoading = true }
        await list.receive(.loaded) { $0.isLoading = false }
        await list.finish()

        #expect(store.quizzes.value == Quiz.samples)
    }

    @Test func showsAnErrorWhenLoadingFails() async {
        struct Offline: Error {}
        let store = QuizStore(api: QuizAPI(fetchQuizzes: { throw Offline() }, create: { _, _ in throw Offline() }))
        let list = TestViewModel(of: QuizList()) { $0[QuizStore.self] = store }

        await list.trigger(.refreshRequested) { $0.isLoading = true }
        await list.receive(.loadFailed("Could not load quizzes.")) {
            $0.isLoading = false
            $0.errorMessage = "Could not load quizzes."
        }

        list.close()
        await list.finish()
    }

    @Test func tappingAQuizOpensIt() async {
        let list = TestViewModel(of: QuizList()) { $0[QuizStore.self] = QuizStore(api: .instant) }
        await list.trigger(.quizTapped(2))
        list.receiveNavigation(to: .quiz(id: 2))
        await list.finish()
    }

    @Test func listOpensTheSheet() async {
        let list = TestViewModel(of: QuizList()) { $0[QuizStore.self] = QuizStore(api: .instant) }
        await list.trigger(.createTapped)
        list.receiveNavigation(to: .createQuiz)
        await list.finish()
    }
}
