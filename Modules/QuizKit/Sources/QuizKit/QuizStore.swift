import BuildUI

/// Every quiz the app knows about. Screens never pass quizzes to each other: they all read the
/// store, and it tells them when the quizzes change.
///
/// A `DependencyInterface`: features read it with `@Dependency(QuizStore.self)` importing only
/// this module, and its live value, which talks to the server, is in `QuizKitImplementation`.
public final class QuizStore: DependencyInterface {
    /// Every quiz, kept up to date: listen to it with `.listen(to: quizStore.quizzes.values(), …)`.
    public let quizzes = Shared<[Quiz]>([])
    private let api: QuizAPI

    public init(api: QuizAPI) {
        self.api = api
    }

    /// Loads the quizzes from the API, and tells every screen.
    public func load() async throws {
        let quizzes = try await api.fetchQuizzes()
        self.quizzes.update { $0 = quizzes }
    }

    /// Saves a new quiz, and tells every screen.
    public func add(title: String, questions: [Question]) async throws -> Quiz {
        let quiz = try await api.create(title, questions)
        quizzes.update { $0.append(quiz) }
        return quiz
    }

    public static let testValue = QuizStore(api: .instant)
    public static let previewValue = QuizStore(api: .instant)

    /// For previews of screens that expect the quizzes to be loaded already.
    public static var previewWithSamples: QuizStore {
        let store = QuizStore(api: .instant)
        store.quizzes.update { $0 = Quiz.samples }
        return store
    }
}
