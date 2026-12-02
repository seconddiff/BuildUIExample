import Foundation

/// Answers the requests the quiz server would, in JSON, after a short wait, so the app runs
/// without a real server. It starts with two quizzes and keeps the ones created.
///
/// - `GET /quizzes`: every quiz.
/// - `POST /quizzes` with a quiz without an `id`: stores it with a new `id` and returns it.
public actor PretendBackend {
    private var quizzes: [StoredQuiz]
    private let delay: Duration

    /// - Parameter delay: How long each answer takes, so loading can be seen.
    public init(delay: Duration) {
        self.quizzes = Self.firstQuizzes
        self.delay = delay
    }

    /// The quizzes the server starts with.
    private static let firstQuizzes = [
        StoredQuiz(id: 1, title: "Capitals", questions: [
            StoredQuestion(text: "Capital of France?", answers: ["Lyon", "Paris", "Nice"], correctAnswerIndex: 1),
            StoredQuestion(text: "Capital of Japan?", answers: ["Tokyo", "Osaka", "Kyoto"], correctAnswerIndex: 0),
        ]),
        StoredQuiz(id: 2, title: "Planets", questions: [
            StoredQuestion(text: "Largest planet?", answers: ["Mars", "Earth", "Jupiter"], correctAnswerIndex: 2),
        ]),
    ]

    /// The server's answer to `request`.
    public func respond(to request: URLRequest) async throws -> (Data, URLResponse) {
        try await Task.sleep(for: delay)
        switch (request.httpMethod, request.url?.path) {
        case ("GET", "/quizzes"):
            return try reply(to: request, status: 200, body: JSONEncoder().encode(quizzes))
        case ("POST", "/quizzes"):
            guard let body = request.httpBody,
                  let newQuiz = try? JSONDecoder().decode(NewQuiz.self, from: body)
            else {
                return try reply(to: request, status: 400, body: Data())
            }
            let id = (quizzes.map(\.id).max() ?? 0) + 1
            let quiz = StoredQuiz(id: id, title: newQuiz.title, questions: newQuiz.questions)
            quizzes.append(quiz)
            return try reply(to: request, status: 201, body: JSONEncoder().encode(quiz))
        default:
            return try reply(to: request, status: 404, body: Data())
        }
    }

    private func reply(to request: URLRequest, status: Int, body: Data) throws -> (Data, URLResponse) {
        guard let url = request.url,
              let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)
        else {
            throw URLError(.badURL)
        }
        return (body, response)
    }
}

// MARK: - The server's own records

/// A quiz as the server keeps it, and sends it.
private nonisolated struct StoredQuiz: Codable, Sendable {
    let id: Int
    let title: String
    let questions: [StoredQuestion]
}

private nonisolated struct StoredQuestion: Codable, Sendable {
    let text: String
    let answers: [String]
    let correctAnswerIndex: Int
}

/// What the app posts to create a quiz.
private nonisolated struct NewQuiz: Decodable, Sendable {
    let title: String
    let questions: [StoredQuestion]
}
