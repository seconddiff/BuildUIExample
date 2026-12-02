import Networking
import QuizKit

nonisolated extension QuizAPI {
    /// Quizzes on `server`.
    static func live(server: Server) -> QuizAPI {
        QuizAPI(
            fetchQuizzes: {
                let dtos: [QuizDTO] = try await server.get("/quizzes")
                return try dtos.map(QuizMapper.quiz)
            },
            create: { title, questions in
                let dto: QuizDTO = try await server.post(
                    "/quizzes",
                    body: QuizMapper.newQuiz(title: title, questions: questions)
                )
                return try QuizMapper.quiz(from: dto)
            }
        )
    }
}
