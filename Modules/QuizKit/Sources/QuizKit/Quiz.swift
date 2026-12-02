/// A quiz: the domain model, shared by every screen.
public nonisolated struct Quiz: Identifiable, Equatable, Sendable {
    public let id: Int
    public var title: String
    public var questions: [Question]

    public init(id: Int, title: String, questions: [Question]) {
        self.id = id
        self.title = title
        self.questions = questions
    }
}

/// One question of a quiz, with its possible answers.
public nonisolated struct Question: Equatable, Sendable {
    public var text: String
    public var answers: [String]
    /// The index in `answers` of the right one.
    public var correctAnswer: Int

    public init(text: String, answers: [String], correctAnswer: Int) {
        self.text = text
        self.answers = answers
        self.correctAnswer = correctAnswer
    }
}
