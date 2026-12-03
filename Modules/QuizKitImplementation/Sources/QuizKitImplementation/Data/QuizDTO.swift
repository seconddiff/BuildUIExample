/// A quiz as the server sends it.
nonisolated struct QuizDTO: Decodable, Equatable, Sendable {
    let id: Int
    let title: String
    let questions: [QuestionDTO]?   // left out when a quiz has none
}

/// A question as the server sends it.
nonisolated struct QuestionDTO: Codable, Equatable, Sendable {
    let text: String
    let answers: [String]
    let correctAnswerIndex: Int
}

/// A quiz to create: the server gives it its ID.
nonisolated struct NewQuizDTO: Codable, Equatable, Sendable {
    let title: String
    let questions: [QuestionDTO]
}
