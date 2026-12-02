import QuizKit

/// What the quiz server sent that the app cannot use.
nonisolated enum QuizAPIError: Error, Equatable {
    case invalidData
}

/// Converts between the server's quizzes and the app's.
nonisolated enum QuizMapper {
    static func quiz(from dto: QuizDTO) throws -> Quiz {
        Quiz(id: dto.id, title: dto.title, questions: try (dto.questions ?? []).map(question))
    }

    static func question(from dto: QuestionDTO) throws -> Question {
        guard dto.answers.indices.contains(dto.correctAnswerIndex) else {
            throw QuizAPIError.invalidData
        }
        return Question(text: dto.text, answers: dto.answers, correctAnswer: dto.correctAnswerIndex)
    }

    static func dto(from quiz: Quiz) -> QuizDTO {
        QuizDTO(id: quiz.id, title: quiz.title, questions: quiz.questions.map(dto))
    }

    static func dto(from question: Question) -> QuestionDTO {
        QuestionDTO(text: question.text, answers: question.answers, correctAnswerIndex: question.correctAnswer)
    }

    static func newQuiz(title: String, questions: [Question]) -> NewQuizDTO {
        NewQuizDTO(title: title, questions: questions.map(dto))
    }
}
