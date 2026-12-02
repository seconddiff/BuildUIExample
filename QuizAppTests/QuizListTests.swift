import BuildUITesting
import Testing
@testable import QuizApp

@MainActor
struct QuizListTests {
    @Test func showsWhatIsInTheStore() async {
        let store = QuizStore(api: .instant)
        let list = TestViewStateProvider(of: QuizList()) { $0[QuizStore.self] = store }

        await list.trigger(.appeared)
        await list.receive(.quizzesChanged([]))   // the store's value now
        store.quizzes.update { $0 = Quiz.samples }   // any screen could do this
        await list.receive(.quizzesChanged(Quiz.samples)) { $0.quizzes = Quiz.samples }

        list.close()
        await list.finish()
    }

    @Test func refreshingLoadsIntoTheStore() async {
        let store = QuizStore(api: .instant)
        let list = TestViewStateProvider(of: QuizList()) { $0[QuizStore.self] = store }

        await list.trigger(.refreshRequested) { $0.isLoading = true }
        await list.receive(.loaded) { $0.isLoading = false }
        await list.finish()

        #expect(store.quizzes.value == Quiz.samples)
    }

    @Test func showsAnErrorWhenLoadingFails() async {
        struct Offline: Error {}
        let store = QuizStore(api: QuizAPI(fetchQuizzes: { throw Offline() }, create: { _, _ in throw Offline() }))
        let list = TestViewStateProvider(of: QuizList()) { $0[QuizStore.self] = store }

        await list.trigger(.refreshRequested) { $0.isLoading = true }
        await list.receive(.loadFailed("Could not load quizzes.")) {
            $0.isLoading = false
            $0.errorMessage = "Could not load quizzes."
        }

        list.close()
        await list.finish()
    }

    @Test func refreshingKeepsCreatedQuizzes() async throws {
        let store = QuizStore(api: .instant)
        try await store.load()
        let europe = try await store.add(title: "Europe", questions: [])
        try await store.load()   // what pull to refresh does
        #expect(store.quizzes.value.contains(europe))
    }

    @Test func twoSavesAtOnceGetDifferentIDs() async throws {
        let store = QuizStore(api: .instant)
        async let first = store.add(title: "A", questions: [])
        async let second = store.add(title: "B", questions: [])
        let ids = try await [first.id, second.id]
        #expect(Set(ids).count == 2)
    }

    @Test func tappingAQuizOpensIt() async {
        let list = TestViewStateProvider(of: QuizList()) { $0[QuizStore.self] = QuizStore(api: .instant) }
        await list.trigger(.quizTapped(2))
        list.receiveNavigation(to: .quiz(id: 2))
        await list.finish()
    }
}
