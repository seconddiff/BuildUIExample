/// A quiz: the domain model, shared by every screen.
nonisolated struct Quiz: Identifiable, Equatable, Sendable {
    let id: Int
    var title: String
    var questions: [Question]
}

nonisolated struct Question: Equatable, Sendable {
    var text: String
    var answers: [String]
    var correctAnswer: Int
}
