import BuildUI
import CreateQuiz
import Testing
@testable import CreateQuizImplementation

private enum HostRoute: Hashable {
    case createQuiz(CreateQuizRoute)
}

@MainActor
struct CreateQuizFeatureTests {
    @Test func everyRouteHasAScreen() {
        let router = Router<HostRoute>().scope(HostRoute.createQuiz)
        _ = CreateQuizFeature().view(for: .details, router: router)
        _ = CreateQuizFeature().view(for: .questions, router: router)
    }

    @Test func eachNewQuizGetsAFreshDraft() {
        var first = DependencyValues(), second = DependencyValues()
        CreateQuizFeature.newDraft(&first)
        CreateQuizFeature.newDraft(&second)

        #expect(first[QuizDraftStore.self] !== second[QuizDraftStore.self])
        #expect(first[QuizDraftStore.self] !== QuizDraftStore.liveValue)
    }
}
