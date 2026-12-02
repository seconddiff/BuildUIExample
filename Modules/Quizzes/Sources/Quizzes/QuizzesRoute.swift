/// Where the quizzes feature can be opened.
public enum QuizzesRoute: Hashable, Sendable {
    case list
}

/// Where the quizzes feature leads, for the app to decide.
public enum QuizzesExit: Equatable, Sendable {
    case quiz(id: Int)
    case createQuiz
}
