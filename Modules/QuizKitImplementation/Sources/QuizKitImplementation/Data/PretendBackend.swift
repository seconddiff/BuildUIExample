import Foundation
import QuizKit

/// Answers the requests the quiz server would, in JSON, after a short wait, so the app runs
/// without a real server. It starts with the sample quizzes and keeps the ones created.
actor PretendBackend {
    private var quizzes: [QuizDTO]
    private let delay: Duration

    init(delay: Duration) {
        self.quizzes = Quiz.samples.map(QuizMapper.dto)
        self.delay = delay
    }

    func respond(to request: URLRequest) async throws -> (Data, URLResponse) {
        try await Task.sleep(for: delay)
        switch (request.httpMethod, request.url?.path) {
        case ("GET", "/quizzes"):
            return try reply(to: request, status: 200, body: JSONEncoder().encode(quizzes))
        case ("POST", "/quizzes"):
            let newQuiz = try JSONDecoder().decode(NewQuizDTO.self, from: request.httpBody ?? Data())
            let id = (quizzes.map(\.id).max() ?? 0) + 1
            let quiz = QuizDTO(id: id, title: newQuiz.title, questions: newQuiz.questions)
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
            throw ServerError.invalidResponse
        }
        return (body, response)
    }
}
