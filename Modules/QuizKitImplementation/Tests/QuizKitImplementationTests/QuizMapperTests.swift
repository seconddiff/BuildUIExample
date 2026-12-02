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

    @Test func quizzesMapToTheServersFormatAndBack() throws {
        for quiz in Quiz.samples {
            #expect(try QuizMapper.quiz(from: QuizMapper.dto(from: quiz)) == quiz)
        }
    }
}
