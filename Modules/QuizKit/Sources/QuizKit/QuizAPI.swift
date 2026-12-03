/// Where quizzes are kept. The live one, talking to the server, is in `QuizKitImplementation`;
/// this module only has `instant`, in memory, for tests and previews.
///
/// `nonisolated` because a dependency's `liveValue` is built from it, off the main actor.
public nonisolated struct QuizAPI: Sendable {
    /// Every quiz the server has.
    public var fetchQuizzes: @Sendable () async throws -> [Quiz]
    /// Saves a new quiz. The server gives it its ID, so two saves never get the same one.
    public var create: @Sendable (_ title: String, _ questions: [Question]) async throws -> Quiz

    public init(
        fetchQuizzes: @escaping @Sendable () async throws -> [Quiz],
        create: @escaping @Sendable (_ title: String, _ questions: [Question]) async throws -> Quiz
    ) {
        self.fetchQuizzes = fetchQuizzes
        self.create = create
    }

    /// Keeps quizzes in memory and answers at once, starting with the samples: for tests and
    /// previews. A new list each time, so tests never see each other's quizzes.
    public static var instant: QuizAPI {
        let quizzes = InstantQuizzes()
        return QuizAPI(
            fetchQuizzes: { await quizzes.all },
            create: { await quizzes.add(title: $0, questions: $1) }
        )
    }
}

/// The quizzes behind `QuizAPI.instant`.
private actor InstantQuizzes {
    private(set) var all = Quiz.samples

    func add(title: String, questions: [Question]) -> Quiz {
        let quiz = Quiz(id: (all.map(\.id).max() ?? 0) + 1, title: title, questions: questions)
        all.append(quiz)
        return quiz
    }
}

extension Quiz {
    /// The quizzes `instant` starts with, for tests and previews.
    public nonisolated static let samples = [
        Quiz(id: 1, title: "Capitals", questions: [
            Question(text: "Capital of France?", answers: ["Lyon", "Paris", "Nice"], correctAnswer: 1),
            Question(text: "Capital of Japan?", answers: ["Tokyo", "Osaka", "Kyoto"], correctAnswer: 0),
        ]),
        Quiz(id: 2, title: "Planets", questions: [
            Question(text: "Largest planet?", answers: ["Mars", "Earth", "Jupiter"], correctAnswer: 2),
        ]),
    ]
}
