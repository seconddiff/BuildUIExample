/// Where quizzes are kept. A real app would call a server; this one talks to a pretend server in
/// memory, which waits a moment so loading and saving can be seen.
///
/// `nonisolated` because a dependency's `liveValue` is built from it, off the main actor.
nonisolated struct QuizAPI: Sendable {
    var fetchQuizzes: @Sendable () async throws -> [Quiz]
    /// Saves a new quiz. The server gives it its ID, so two saves never get the same one.
    var create: @Sendable (_ title: String, _ questions: [Question]) async throws -> Quiz

    static let live = QuizAPI.inMemory(delay: .milliseconds(600))

    /// Answers at once. A new server each time, so tests never see each other's quizzes.
    static var instant: QuizAPI { .inMemory(delay: .zero) }

    static func inMemory(delay: Duration) -> QuizAPI {
        let server = InMemoryQuizServer(delay: delay)
        return QuizAPI(
            fetchQuizzes: { try await server.quizzes() },
            create: { try await server.create(title: $0, questions: $1) }
        )
    }
}

/// The pretend server: keeps the quizzes, starting with the samples.
actor InMemoryQuizServer {
    private var stored = Quiz.samples
    private let delay: Duration

    init(delay: Duration) {
        self.delay = delay
    }

    func quizzes() async throws -> [Quiz] {
        try await Task.sleep(for: delay)
        return stored
    }

    func create(title: String, questions: [Question]) async throws -> Quiz {
        try await Task.sleep(for: delay)
        let quiz = Quiz(id: (stored.map(\.id).max() ?? 0) + 1, title: title, questions: questions)
        stored.append(quiz)
        return quiz
    }
}

extension Quiz {
    nonisolated static let samples = [
        Quiz(id: 1, title: "Capitals", questions: [
            Question(text: "Capital of France?", answers: ["Lyon", "Paris", "Nice"], correctAnswer: 1),
            Question(text: "Capital of Japan?", answers: ["Tokyo", "Osaka", "Kyoto"], correctAnswer: 0),
        ]),
        Quiz(id: 2, title: "Planets", questions: [
            Question(text: "Largest planet?", answers: ["Mars", "Earth", "Jupiter"], correctAnswer: 2),
        ]),
    ]
}
