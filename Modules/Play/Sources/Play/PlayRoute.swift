/// Where the play feature can be opened, and the screens it moves between.
public enum PlayRoute: Hashable, Sendable {
    case quiz(id: Int)
    case results(quizID: Int, score: Int, total: Int)
}
