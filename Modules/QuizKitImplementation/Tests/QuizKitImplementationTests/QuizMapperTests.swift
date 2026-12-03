import Foundation
import QuizKit
import Testing
@testable import QuizKitImplementation

struct QuizMapperTests {
    @Test func quizzesAreMappedFromTheServersJSON() throws {
        let json = Data(#"""
            [
                {"id": 1, "title": "Planets", "questions": [
                    {"text": "Largest planet?", "answers": ["Mars", "Jupiter"], "correctAnswerIndex": 1}
                ]},
                {"id": 2, "title": "Empty"}
            ]
            """#.utf8)
        let dtos = try JSONDecoder().decode([QuizDTO].self, from: json)

        #expect(try dtos.map(QuizMapper.quiz) == [
            Quiz(id: 1, title: "Planets", questions: [
                Question(text: "Largest planet?", answers: ["Mars", "Jupiter"], correctAnswer: 1),
            ]),
            Quiz(id: 2, title: "Empty", questions: []),
        ])
    }

    @Test func aCorrectAnswerThatIsNotAnAnswerIsInvalid() {
        let dto = QuestionDTO(text: "Largest planet?", answers: ["Mars"], correctAnswerIndex: 3)

        #expect(throws: QuizAPIError.invalidData) { try QuizMapper.question(from: dto) }
    }

    @Test func aNewQuizIsSentInTheServersFormat() throws {
        /// What the server reads, in its own names.
        struct Sent: Decodable, Equatable {
            struct Question: Decodable, Equatable {
                let text: String
                let answers: [String]
                let correctAnswerIndex: Int
            }

            let title: String
            let questions: [Question]
        }
        let question = Question(text: "Largest planet?", answers: ["Mars", "Jupiter"], correctAnswer: 1)

        let json = try JSONEncoder().encode(QuizMapper.newQuiz(title: "Planets", questions: [question]))

        #expect(try JSONDecoder().decode(Sent.self, from: json) == Sent(
            title: "Planets",
            questions: [Sent.Question(text: "Largest planet?", answers: ["Mars", "Jupiter"], correctAnswerIndex: 1)]
        ))
    }
}
