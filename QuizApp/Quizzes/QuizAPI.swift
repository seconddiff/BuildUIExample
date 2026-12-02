/// Where quizzes are kept. A real app would call a server; this one keeps them in memory and
/// waits a moment, so loading and saving can be seen.
///
/// `nonisolated` because a dependency's `liveValue` is built from it, off the main actor.
nonisolated struct QuizAPI: Sendable {
    var fetchQuizzes: @Sendable () async throws -> [Quiz]
    var save: @Sendable (Quiz) async throws -> Quiz

    static let live = QuizAPI(
        fetchQuizzes: {
            try await Task.sleep(for: .milliseconds(600))
            return Quiz.samples
        },
        save: { quiz in
            try await Task.sleep(for: .milliseconds(600))
            return quiz
        }
    )

    /// Answers at once, with the sample quizzes.
    static let instant = QuizAPI(
        fetchQuizzes: { Quiz.samples },
        save: { $0 }
    )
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
