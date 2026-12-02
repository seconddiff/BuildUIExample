import BuildUI

/// Every quiz the app knows about. Screens never pass quizzes to each other: they all read the
/// store, and it tells them when the quizzes change.
final class QuizStore: DependencyKey {
    let quizzes = Shared<[Quiz]>([])
    private let api: QuizAPI

    init(api: QuizAPI) {
        self.api = api
    }

    /// Loads the quizzes from the API, and tells every screen.
    func load() async throws {
        let quizzes = try await api.fetchQuizzes()
        self.quizzes.update { $0 = quizzes }
    }

    /// Saves a new quiz, and tells every screen.
    func add(title: String, questions: [Question]) async throws -> Quiz {
        let id = (quizzes.value.map(\.id).max() ?? 0) + 1
        let quiz = try await api.save(Quiz(id: id, title: title, questions: questions))
        quizzes.update { $0.append(quiz) }
        return quiz
    }

    static let liveValue = QuizStore(api: .live)
    static let testValue = QuizStore(api: .instant)
    static let previewValue = QuizStore(api: .instant)

    /// For previews of screens that expect the quizzes to be loaded already.
    static var previewWithSamples: QuizStore {
        let store = QuizStore(api: .instant)
        store.quizzes.update { $0 = Quiz.samples }
        return store
    }
}
